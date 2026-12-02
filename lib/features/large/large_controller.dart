import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../core/scanner/large_files.dart';
import '../../core/scanner/models.dart';
import '../cleanup/cleanup_common.dart';
import '../scan/scan_controller.dart';

/// Size tree built from the last scan. Heavy for big scans, so it is
/// computed once per scan result and cached by the provider.
final folderTreeProvider = Provider<FolderNode?>((ref) {
  final files = ref.watch(scanControllerProvider.select((s) => s.files));
  final roots = ref.watch(scanControllerProvider.select((s) => s.roots));
  if (files.isEmpty) return null;
  return buildFolderTree(files, roots);
});

final topFilesProvider = Provider<List<FileEntry>>((ref) {
  final files = ref.watch(scanControllerProvider.select((s) => s.files));
  return topLargest(files, n: 50);
});

class LargeState {
  const LargeState({
    this.showTreemap = false,
    this.trail = const [],
    this.selected = const {},
    this.report,
    this.cleaning = false,
  });

  final bool showTreemap;

  /// Path of folders opened in the treemap, from the top.
  final List<FolderNode> trail;
  final Set<String> selected;
  final CleanReport? report;
  final bool cleaning;

  LargeState copyWith({
    bool? showTreemap,
    List<FolderNode>? trail,
    Set<String>? selected,
    CleanReport? report,
    bool? cleaning,
  }) =>
      LargeState(
        showTreemap: showTreemap ?? this.showTreemap,
        trail: trail ?? this.trail,
        selected: selected ?? this.selected,
        report: report ?? this.report,
        cleaning: cleaning ?? this.cleaning,
      );
}

final largeControllerProvider =
    NotifierProvider<LargeController, LargeState>(LargeController.new);

class LargeController extends Notifier<LargeState> {
  @override
  LargeState build() {
    // A new scan invalidates the old trail and selection.
    ref.listen(scanControllerProvider.select((s) => s.files), (_, _) {
      state = const LargeState();
    });
    return const LargeState();
  }

  void setView({required bool treemap}) => state = state.copyWith(showTreemap: treemap);

  void open(FolderNode node) => state = state.copyWith(trail: [...state.trail, node]);

  /// Go back to [index] in the trail; -1 means the top.
  void goTo(int index) =>
      state = state.copyWith(trail: state.trail.sublist(0, index + 1));

  void toggle(String path) {
    final next = {...state.selected};
    if (!next.remove(path)) next.add(path);
    state = state.copyWith(selected: next);
  }

  void clearSelection() => state = state.copyWith(selected: const {});

  /// Ctrl+A: selects every file in the top list.
  void selectAll() => state = state.copyWith(
      selected: {for (final f in ref.read(topFilesProvider)) f.path});

  List<CleanItem> selectedItems() => [
        for (final f in ref.read(topFilesProvider))
          if (state.selected.contains(f.path))
            CleanItem(path: f.path, size: f.size, category: ItemCategory.large),
      ];

  int get selectedBytes => selectedItems().fold(0, (a, i) => a + i.size);

  Future<CleanReport> runClean() async {
    state = state.copyWith(cleaning: true);
    final mode = ref.read(simulateProvider) ? CleanMode.simulate : CleanMode.clean;
    final report =
        await ref.read(cleanerServiceProvider).run(selectedItems(), mode: mode);
    if (mode == CleanMode.clean) {
      final gone = report.processed.map((i) => i.path).toSet();
      ref.read(scanControllerProvider.notifier).removeFiles(gone);
      state = LargeState(report: report, showTreemap: state.showTreemap);
    } else {
      state = state.copyWith(report: report, cleaning: false);
    }
    return report;
  }
}
