import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../core/cleaner/safety_rules.dart';
import '../../core/db/providers.dart';
import '../../core/scanner/models.dart';
import '../../core/scanner/scan_worker.dart';
import '../cleanup/cleanup_common.dart';
import '../settings/settings_controller.dart';

enum ScanPhase { idle, scanning, done, failed }

enum KeepStrategy { newest, oldest, shortestPath }

class ScanState {
  const ScanState({
    this.roots = const [],
    this.phase = ScanPhase.idle,
    this.stage = '',
    this.done = 0,
    this.total = 0,
    this.current = '',
    this.files = const [],
    this.groups = const [],
    this.skipped = const [],
    this.error,
    this.blockedPath,
    this.blockedCode,
    this.selected = const {},
    this.lastReport,
    this.cleaning = false,
    this.wasCancelled = false,
  });

  final List<String> roots;
  final ScanPhase phase;
  final String stage;
  final int done;
  final int total;
  final String current;
  final List<FileEntry> files;
  final List<DuplicateGroup> groups;
  final List<String> skipped;
  final String? error;

  /// A folder the user tried to add but the safety rules refused.
  final String? blockedPath;
  final BlockCode? blockedCode;

  /// Paths of duplicate files marked for removal.
  final Set<String> selected;
  final CleanReport? lastReport;
  final bool cleaning;
  final bool wasCancelled;

  int get totalWasted => groups.fold(0, (a, g) => a + g.wastedBytes);

  int get selectedBytes {
    var sum = 0;
    for (final g in groups) {
      for (final f in g.files) {
        if (selected.contains(f.path)) sum += f.size;
      }
    }
    return sum;
  }

  ScanState copyWith({
    List<String>? roots,
    ScanPhase? phase,
    String? stage,
    int? done,
    int? total,
    String? current,
    List<FileEntry>? files,
    List<DuplicateGroup>? groups,
    List<String>? skipped,
    String? error,
    String? blockedPath,
    BlockCode? blockedCode,
    Set<String>? selected,
    CleanReport? lastReport,
    bool clearReport = false,
    bool? cleaning,
    bool? wasCancelled,
  }) =>
      ScanState(
        roots: roots ?? this.roots,
        phase: phase ?? this.phase,
        stage: stage ?? this.stage,
        done: done ?? this.done,
        total: total ?? this.total,
        current: current ?? this.current,
        files: files ?? this.files,
        groups: groups ?? this.groups,
        skipped: skipped ?? this.skipped,
        error: error,
        blockedPath: blockedPath,
        blockedCode: blockedCode,
        selected: selected ?? this.selected,
        lastReport: clearReport ? null : (lastReport ?? this.lastReport),
        cleaning: cleaning ?? this.cleaning,
        wasCancelled: wasCancelled ?? this.wasCancelled,
      );
}

final safetyRulesProvider = Provider<SafetyRules>(
  (ref) => SafetyRules(exclusions: ref.watch(exclusionsProvider)),
);

final cleanerServiceProvider = Provider<CleanerService>((ref) {
  final db = ref.watch(databaseProvider);
  return CleanerService(
    rules: ref.watch(safetyRulesProvider),
    onReport: (report) {
      db.recordSession(report);
      ref.invalidate(historyProvider);
    },
  );
});

final scanControllerProvider =
    NotifierProvider<ScanController, ScanState>(ScanController.new);

class ScanController extends Notifier<ScanState> {
  ScanHandle? _handle;
  StreamSubscription<ScanEvent>? _sub;

  @override
  ScanState build() {
    ref.onDispose(() {
      _handle?.cancel();
      unawaited(_sub?.cancel());
    });
    return const ScanState();
  }

  void addRoot(String path) {
    if (state.roots.contains(path)) return;
    final verdict = ref.read(safetyRulesProvider).check(path);
    if (!verdict.allowed) {
      state = state.copyWith(blockedPath: path, blockedCode: verdict.code);
      return;
    }
    state = state.copyWith(roots: [...state.roots, path]);
  }

  void removeRoot(String path) {
    state = state.copyWith(roots: state.roots.where((r) => r != path).toList());
  }


  void start() {
    if (state.roots.isEmpty || state.phase == ScanPhase.scanning) return;
    state = state.copyWith(
      phase: ScanPhase.scanning,
      stage: 'walk',
      done: 0,
      total: 0,
      current: '',
      groups: const [],
      files: const [],
      skipped: const [],
      selected: const {},
      clearReport: true,
      wasCancelled: false,
    );
    final db = ref.read(databaseProvider);
    final handle = startScan(ScanRequest(
      roots: state.roots,
      exclusions: ref.read(exclusionsProvider),
      minSize: ref.read(settingsProvider).minSizeBytes,
      cache: db.loadHashCache(state.roots),
    ));
    _handle = handle;
    _sub = handle.events.listen(_onEvent);
  }

  void cancel() => _handle?.cancel();

  void _onEvent(ScanEvent e) {
    switch (e) {
      case ScanProgress():
        state = state.copyWith(
            stage: e.stage, done: e.done, total: e.total, current: e.current);
      case ScanDone():
        ref.read(databaseProvider).saveHashes(e.result.newHashes);
        state = state.copyWith(
          phase: ScanPhase.done,
          files: e.files,
          groups: e.result.groups,
          skipped: e.skipped,
          wasCancelled: e.cancelled,
        );
      case ScanFailed():
        state = state.copyWith(phase: ScanPhase.failed, error: e.message);
    }
  }

  // --- Selection -----------------------------------------------------------

  /// Marks every file except one per group, chosen by [strategy].
  void autoSelect(KeepStrategy strategy) {
    final selected = <String>{};
    for (final g in state.groups) {
      final keep = _pickKeep(g, strategy);
      for (final f in g.files) {
        if (f.path != keep.path) selected.add(f.path);
      }
    }
    state = state.copyWith(selected: selected);
  }

  FileEntry _pickKeep(DuplicateGroup g, KeepStrategy s) {
    final files = [...g.files];
    switch (s) {
      case KeepStrategy.newest:
        files.sort((a, b) => b.mtime.compareTo(a.mtime));
      case KeepStrategy.oldest:
        files.sort((a, b) => a.mtime.compareTo(b.mtime));
      case KeepStrategy.shortestPath:
        files.sort((a, b) => a.path.length.compareTo(b.path.length));
    }
    return files.first;
  }

  void clearSelection() => state = state.copyWith(selected: const {});

  /// Forgets files that were removed elsewhere (for example from the large
  /// files page) so every list stays consistent.
  void removeFiles(Set<String> paths) {
    if (paths.isEmpty) return;
    final groups = <DuplicateGroup>[];
    for (final g in state.groups) {
      final left = g.files.where((f) => !paths.contains(f.path)).toList();
      if (left.length > 1) {
        groups.add(DuplicateGroup(hash: g.hash, size: g.size, files: left));
      }
    }
    state = state.copyWith(
      files: state.files.where((f) => !paths.contains(f.path)).toList(),
      groups: groups,
      selected: state.selected.difference(paths),
    );
  }

  /// Back to the folder picker, keeping the chosen folders.
  void reset() => state = ScanState(roots: state.roots);

  /// Toggles one file. A group must always keep at least one copy.
  bool toggle(DuplicateGroup group, FileEntry file) {
    final next = {...state.selected};
    if (next.contains(file.path)) {
      next.remove(file.path);
    } else {
      final remaining =
          group.files.where((f) => f.path != file.path && !next.contains(f.path));
      if (remaining.isEmpty) return false; // would delete every copy
      next.add(file.path);
    }
    state = state.copyWith(selected: next);
    return true;
  }

  // --- Cleaning ------------------------------------------------------------

  List<CleanItem> selectedItems() {
    final items = <CleanItem>[];
    for (final g in state.groups) {
      for (final f in g.files) {
        if (state.selected.contains(f.path)) {
          items.add(CleanItem(
              path: f.path, size: f.size, category: ItemCategory.duplicate));
        }
      }
    }
    return items;
  }

  Future<CleanReport> runClean() async {
    state = state.copyWith(cleaning: true);
    final mode = ref.read(simulateProvider) ? CleanMode.simulate : CleanMode.clean;
    final report = await ref
        .read(cleanerServiceProvider)
        .run(selectedItems(), mode: mode);
    if (mode == CleanMode.clean) {
      final gone = report.processed.map((i) => i.path).toSet();
      final groups = <DuplicateGroup>[];
      for (final g in state.groups) {
        final left = g.files.where((f) => !gone.contains(f.path)).toList();
        if (left.length > 1) {
          groups.add(DuplicateGroup(hash: g.hash, size: g.size, files: left));
        }
      }
      state = state.copyWith(
        groups: groups,
        selected: state.selected.difference(gone),
        lastReport: report,
        cleaning: false,
      );
    } else {
      state = state.copyWith(lastReport: report, cleaning: false);
    }
    return report;
  }
}
