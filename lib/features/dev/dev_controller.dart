import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../core/cleaner/safety_rules.dart';
import '../../core/dev/dev_folder_detector.dart';
import '../../core/db/providers.dart';
import '../cleanup/cleanup_common.dart';
import '../scan/scan_controller.dart';

class DevState {
  const DevState({
    this.roots = const [],
    this.folders = const [],
    this.scanning = false,
    this.scanned = false,
    this.selected = const {},
    this.report,
    this.cleaning = false,
    this.error,
    this.blockedPath,
    this.blockedCode,
  });

  final List<String> roots;
  final List<DevFolder> folders;
  final bool scanning;
  final bool scanned;
  final Set<String> selected;
  final CleanReport? report;
  final bool cleaning;
  final String? error;
  final String? blockedPath;
  final BlockCode? blockedCode;

  int get totalBytes => folders.where((f) => f.removable).fold(0, (a, f) => a + f.size);

  int get selectedBytes => folders
      .where((f) => selected.contains(f.path))
      .fold(0, (a, f) => a + f.size);

  DevState copyWith({
    List<String>? roots,
    List<DevFolder>? folders,
    bool? scanning,
    bool? scanned,
    Set<String>? selected,
    CleanReport? report,
    bool clearReport = false,
    bool? cleaning,
    String? error,
    String? blockedPath,
    BlockCode? blockedCode,
  }) =>
      DevState(
        roots: roots ?? this.roots,
        folders: folders ?? this.folders,
        scanning: scanning ?? this.scanning,
        scanned: scanned ?? this.scanned,
        selected: selected ?? this.selected,
        report: clearReport ? null : (report ?? this.report),
        cleaning: cleaning ?? this.cleaning,
        error: error,
        blockedPath: blockedPath,
        blockedCode: blockedCode,
      );
}

final devControllerProvider =
    NotifierProvider<DevController, DevState>(DevController.new);

class DevController extends Notifier<DevState> {
  @override
  DevState build() {
    final coding = Directory(r'D:\Coding');
    return DevState(roots: coding.existsSync() ? [coding.path] : const []);
  }

  void addRoot(String path) {
    if (state.roots.contains(path)) return;
    final v = ref.read(safetyRulesProvider).check(path);
    if (!v.allowed) {
      state = state.copyWith(blockedPath: path, blockedCode: v.code);
      return;
    }
    state = state.copyWith(roots: [...state.roots, path]);
  }

  void removeRoot(String path) =>
      state = state.copyWith(roots: state.roots.where((r) => r != path).toList());

  Future<void> scan() async {
    if (state.scanning || state.roots.isEmpty) return;
    state = state.copyWith(scanning: true, clearReport: true);
    try {
      final folders = await findDevFoldersInBackground(state.roots,
          exclusions: ref.read(exclusionsProvider));
      state = state.copyWith(
        folders: folders,
        scanning: false,
        scanned: true,
        // Nothing is pre-selected: the user decides per project.
        selected: const {},
      );
    } catch (e) {
      state = state.copyWith(scanning: false, error: '$e');
    }
  }

  void toggle(DevFolder f) {
    if (!f.removable) return;
    final next = {...state.selected};
    if (!next.remove(f.path)) next.add(f.path);
    state = state.copyWith(selected: next);
  }

  void selectAllSafe() => state = state.copyWith(
      selected: {for (final f in state.folders) if (f.removable) f.path});

  void clearSelection() => state = state.copyWith(selected: const {});

  List<CleanItem> selectedItems() => [
        for (final f in state.folders)
          if (state.selected.contains(f.path) && f.removable)
            CleanItem(path: f.path, size: f.size, category: ItemCategory.dev),
      ];

  Future<CleanReport> runClean() async {
    state = state.copyWith(cleaning: true);
    final mode = ref.read(simulateProvider) ? CleanMode.simulate : CleanMode.clean;
    final report =
        await ref.read(cleanerServiceProvider).run(selectedItems(), mode: mode);
    if (mode == CleanMode.clean) {
      final gone = report.processed.map((i) => i.path).toSet();
      state = state.copyWith(
        folders: state.folders.where((f) => !gone.contains(f.path)).toList(),
        selected: state.selected.difference(gone),
        report: report,
        cleaning: false,
      );
    } else {
      state = state.copyWith(report: report, cleaning: false);
    }
    return report;
  }
}
