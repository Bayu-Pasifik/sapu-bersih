import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cleaner/cleaner_service.dart';
import '../../core/cleaner/recycle_bin.dart';
import '../../core/junk/junk_categories.dart';
import '../../core/junk/junk_scanner.dart';
import '../../core/scanner/downloads_scanner.dart';
import '../../core/db/providers.dart';
import '../cleanup/cleanup_common.dart';
import '../scan/scan_controller.dart';
import '../settings/settings_controller.dart';

const oldDownloadsId = 'old_downloads';

class JunkState {
  const JunkState({
    this.findings = const [],
    this.scanning = false,
    this.scanned = false,
    this.selected = const {},
    this.report,
    this.cleaning = false,
  });

  final List<JunkFinding> findings;
  final bool scanning;
  final bool scanned;

  /// Selected category ids.
  final Set<String> selected;
  final CleanReport? report;
  final bool cleaning;

  JunkFinding? byId(String id) {
    for (final f in findings) {
      if (f.spec.id == id) return f;
    }
    return null;
  }

  int get selectedBytes => findings
      .where((f) => selected.contains(f.spec.id))
      .fold(0, (a, f) => a + f.totalBytes);

  int get totalBytes => findings.fold(0, (a, f) => a + f.totalBytes);

  JunkState copyWith({
    List<JunkFinding>? findings,
    bool? scanning,
    bool? scanned,
    Set<String>? selected,
    CleanReport? report,
    bool clearReport = false,
    bool? cleaning,
  }) =>
      JunkState(
        findings: findings ?? this.findings,
        scanning: scanning ?? this.scanning,
        scanned: scanned ?? this.scanned,
        selected: selected ?? this.selected,
        report: clearReport ? null : (report ?? this.report),
        cleaning: cleaning ?? this.cleaning,
      );
}

final junkControllerProvider =
    NotifierProvider<JunkController, JunkState>(JunkController.new);

class JunkController extends Notifier<JunkState> {
  @override
  JunkState build() => const JunkState();

  Future<void> scan() async {
    if (state.scanning) return;
    state = state.copyWith(scanning: true, clearReport: true);
    final days = ref.read(settingsProvider).downloadDays;
    try {
      final findings = await scanJunk(defaultJunkSpecs(),
          exclusions: ref.read(exclusionsProvider));
      final withBytes = <JunkFinding>[];
      for (final f in findings) {
        if (f.spec.special == 'recycleBin') {
          withBytes.add(JunkFinding(
              spec: f.spec, items: const [], bytes: RecycleBinStats.query().bytes));
        } else {
          withBytes.add(f);
        }
      }
      final downloads =
          await scanOldDownloads(defaultDownloadsFolder(),
              olderThanDays: days, exclusions: ref.read(exclusionsProvider));
      withBytes.add(JunkFinding(
        spec: JunkSpec(
          id: oldDownloadsId,
          name: 'Installer dan unduhan lama',
          description:
              'File .exe, .msi, .zip, .iso, .7z, .rar di Downloads yang tidak disentuh $days hari. Masuk Recycle Bin.',
          roots: const [],
          permanent: false,
        ),
        items: downloads,
      ));
      // Safe categories start selected; ones needing admin or irreversible
      // ones (Recycle Bin, downloads) start unselected.
      final selected = {
        for (final f in withBytes)
          if (!f.spec.needsAdmin &&
              f.spec.special == null &&
              f.spec.id != oldDownloadsId &&
              f.items.isNotEmpty)
            f.spec.id,
      };
      state = state.copyWith(
          findings: withBytes, scanning: false, scanned: true, selected: selected);
    } catch (_) {
      state = state.copyWith(scanning: false);
      rethrow;
    }
  }


  /// Ctrl+A: selects every category that is safe by default (not the
  /// Recycle Bin, not the ones that need admin, not old downloads).
  void selectAll() => state = state.copyWith(selected: {
        for (final f in state.findings)
          if (!f.spec.needsAdmin &&
              f.spec.special == null &&
              f.spec.id != oldDownloadsId &&
              f.items.isNotEmpty)
            f.spec.id,
      });

  void toggle(String id) {
    final next = {...state.selected};
    if (!next.remove(id)) next.add(id);
    state = state.copyWith(selected: next);
  }

  /// Items passed to the cleaner (excludes the Recycle Bin, which has its own API).
  List<CleanItem> selectedItems() => [
        for (final f in state.findings)
          if (state.selected.contains(f.spec.id) && f.spec.special == null) ...f.items,
      ];

  /// What the confirmation dialog lists: the items plus a line for the bin.
  List<CleanItem> confirmItems() {
    final items = [...selectedItems()];
    final bin = state.byId('recycle_bin');
    if (bin != null && state.selected.contains('recycle_bin')) {
      items.add(CleanItem(
        path: 'Recycle Bin (dikosongkan permanen)',
        size: bin.bytes,
        category: ItemCategory.junk,
        permanent: true,
      ));
    }
    return items;
  }

  Future<CleanReport> runClean() async {
    state = state.copyWith(cleaning: true);
    final simulate = ref.read(simulateProvider);
    final mode = simulate ? CleanMode.simulate : CleanMode.clean;
    final report =
        await ref.read(cleanerServiceProvider).run(selectedItems(), mode: mode);

    var processed = report.processed;
    final bin = state.byId('recycle_bin');
    if (bin != null && state.selected.contains('recycle_bin')) {
      final emptied = simulate || await RecycleBinStats.emptyAll();
      final entry = CleanItem(
          path: 'Recycle Bin', size: bin.bytes, category: ItemCategory.junk);
      if (emptied) processed = [...processed, entry];
    }
    final merged = CleanReport(
      mode: mode,
      processed: processed,
      blocked: report.blocked,
      failed: report.failed,
    );
    state = state.copyWith(report: merged, cleaning: false);

    if (mode == CleanMode.clean) {
      await _rescanAfterClean();
    }
    return merged;
  }

  Future<void> _rescanAfterClean() async {
    final keepReport = state.report;
    final keepSelected = state.selected;
    await scan();
    state = state.copyWith(report: keepReport, selected: {
      for (final id in keepSelected)
        if (state.byId(id)?.totalBytes != 0) id,
    });
  }
}
