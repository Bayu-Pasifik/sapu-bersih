import 'dart:async';
import 'dart:isolate';

import '../cleaner/safety_rules.dart';
import 'duplicate_finder.dart';
import 'models.dart';
import 'walker.dart';

/// Parameters for a duplicate scan. Only plain data, so it can cross isolates.
class ScanRequest {
  const ScanRequest({
    required this.roots,
    this.exclusions = const [],
    this.minSize = 1,
    this.cache = const {},
  });

  final List<String> roots;
  final List<String> exclusions;
  final int minSize;
  final Map<String, CachedHash> cache;
}

sealed class ScanEvent {
  const ScanEvent();
}

class ScanProgress extends ScanEvent {
  const ScanProgress(this.stage, this.done, this.total, [this.current = '']);

  /// `walk`, `partial` or `full`.
  final String stage;
  final int done;
  final int total;
  final String current;
}

class ScanDone extends ScanEvent {
  const ScanDone({
    required this.files,
    required this.result,
    required this.skipped,
    required this.cancelled,
  });

  final List<FileEntry> files;
  final FindResult result;
  final List<String> skipped;
  final bool cancelled;
}

class ScanFailed extends ScanEvent {
  const ScanFailed(this.message);
  final String message;
}

/// Handle for a running scan.
class ScanHandle {
  ScanHandle._(this.events, this._cancel);

  final Stream<ScanEvent> events;
  final void Function() _cancel;

  void cancel() => _cancel();
}

/// Runs walking and hashing in a separate isolate so the UI stays smooth.
ScanHandle startScan(ScanRequest request) {
  final controller = StreamController<ScanEvent>();
  final fromWorker = ReceivePort();
  Isolate? isolate;
  SendPort? toWorker;
  var cancelRequested = false;

  fromWorker.listen((message) {
    if (message is SendPort) {
      toWorker = message;
      if (cancelRequested) message.send('cancel');
    } else if (message is ScanEvent) {
      controller.add(message);
      if (message is ScanDone || message is ScanFailed) {
        fromWorker.close();
        isolate?.kill();
        unawaited(controller.close());
      }
    }
  });

  Isolate.spawn(_workerMain, (fromWorker.sendPort, request)).then(
    (i) => isolate = i,
    onError: (Object e) {
      controller.add(ScanFailed('$e'));
      fromWorker.close();
      unawaited(controller.close());
    },
  );

  return ScanHandle._(controller.stream, () {
    cancelRequested = true;
    toWorker?.send('cancel');
  });
}

Future<void> _workerMain((SendPort, ScanRequest) args) async {
  final (out, req) = args;
  final inbox = ReceivePort();
  var cancelled = false;
  inbox.listen((m) {
    if (m == 'cancel') cancelled = true;
  });
  out.send(inbox.sendPort);

  try {
    final rules = SafetyRules(exclusions: req.exclusions);
    final walk = await walkFolders(
      req.roots,
      rules: rules,
      minSize: req.minSize,
      isCancelled: () => cancelled,
      onProgress: (n, dir) => out.send(ScanProgress('walk', n, 0, dir)),
    );
    final result = await const DuplicateFinder().find(
      walk.files,
      cache: req.cache,
      isCancelled: () => cancelled,
      onProgress: (stage, done, total) =>
          out.send(ScanProgress(stage, done, total)),
    );
    out.send(ScanDone(
      files: walk.files,
      result: result,
      skipped: walk.skippedPaths,
      cancelled: cancelled || walk.cancelled || result.cancelled,
    ));
  } catch (e) {
    out.send(ScanFailed('$e'));
  } finally {
    inbox.close();
  }
}
