import 'dart:io';

import 'recycle_bin.dart';
import 'safety_rules.dart';

enum CleanMode { simulate, clean }

enum ItemCategory { duplicate, junk, dev, download, large }

/// One thing the user wants removed.
class CleanItem {
  const CleanItem({
    required this.path,
    required this.size,
    required this.category,
    this.permanent = false,
  });

  final String path;
  final int size;
  final ItemCategory category;

  /// Only for caches that are explicitly safe to delete without the
  /// Recycle Bin. Still goes through the safety rules.
  final bool permanent;
}

class BlockedItem {
  const BlockedItem(this.item, this.reason);
  final CleanItem item;
  final String reason;
}

class CleanReport {
  const CleanReport({
    required this.mode,
    required this.processed,
    required this.blocked,
    required this.failed,
  });

  final CleanMode mode;

  /// Items moved (clean) or that would be moved (simulate).
  final List<CleanItem> processed;
  final List<BlockedItem> blocked;
  final List<CleanItem> failed;

  int get bytes => processed.fold(0, (a, i) => a + i.size);
  bool get touchedDisk => mode == CleanMode.clean;
}

typedef PermanentDelete = Future<void> Function(String path);

Future<void> _deleteForever(String path) async {
  final type = FileSystemEntity.typeSync(path, followLinks: false);
  if (type == FileSystemEntityType.directory) {
    await Directory(path).delete(recursive: true);
  } else {
    await File(path).delete();
  }
}

/// Removes items safely: validate, simulate or move to the Recycle Bin.
class CleanerService {
  CleanerService({
    required this.rules,
    RecycleBin? recycleBin,
    this.permanentDelete = _deleteForever,
    this.batchSize = 50,
    this.onReport,
  }) : recycleBin = recycleBin ?? WindowsRecycleBin();

  final SafetyRules rules;
  final RecycleBin recycleBin;
  final PermanentDelete permanentDelete;
  final int batchSize;

  /// Called with every finished report (used to write the history).
  final void Function(CleanReport report)? onReport;

  Future<CleanReport> run(
    List<CleanItem> items, {
    CleanMode mode = CleanMode.simulate,
    void Function(int done, int total)? onProgress,
  }) async {
    final report = await _run(items, mode: mode, onProgress: onProgress);
    onReport?.call(report);
    return report;
  }

  Future<CleanReport> _run(
    List<CleanItem> items, {
    CleanMode mode = CleanMode.simulate,
    void Function(int done, int total)? onProgress,
  }) async {
    final blocked = <BlockedItem>[];
    final ok = <CleanItem>[];
    final seen = <String>{};

    for (final item in items) {
      final key = SafetyRules.normalize(item.path);
      if (!seen.add(key)) continue; // same path twice
      final verdict = rules.check(item.path);
      if (!verdict.allowed) {
        blocked.add(BlockedItem(item, verdict.reason ?? 'Diblokir'));
        continue;
      }
      if (FileSystemEntity.typeSync(item.path, followLinks: false) ==
          FileSystemEntityType.notFound) {
        blocked.add(BlockedItem(item, 'File sudah tidak ada'));
        continue;
      }
      ok.add(item);
    }

    if (mode == CleanMode.simulate) {
      return CleanReport(
          mode: mode, processed: ok, blocked: blocked, failed: const []);
    }

    final processed = <CleanItem>[];
    final failed = <CleanItem>[];
    var done = 0;

    final permanent = ok.where((i) => i.permanent).toList();
    final toBin = ok.where((i) => !i.permanent).toList();

    for (final item in permanent) {
      try {
        await permanentDelete(item.path);
        processed.add(item);
      } on FileSystemException {
        failed.add(item);
      }
      onProgress?.call(++done, ok.length);
    }

    for (var i = 0; i < toBin.length; i += batchSize) {
      final batch = toBin.sublist(i, (i + batchSize).clamp(0, toBin.length));
      final res = await recycleBin.moveToRecycleBin(batch.map((e) => e.path).toList());
      if (res.ok) {
        processed.addAll(batch);
      } else {
        // Find which ones failed by retrying one by one.
        for (final item in batch) {
          if (FileSystemEntity.typeSync(item.path, followLinks: false) ==
              FileSystemEntityType.notFound) {
            processed.add(item); // the batch already moved it
            continue;
          }
          final single = await recycleBin.moveToRecycleBin([item.path]);
          (single.ok ? processed : failed).add(item);
        }
      }
      done += batch.length;
      onProgress?.call(done, ok.length);
    }

    return CleanReport(
        mode: mode, processed: processed, blocked: blocked, failed: failed);
  }
}
