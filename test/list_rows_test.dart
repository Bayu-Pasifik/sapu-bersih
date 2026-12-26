import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sapubersih/app.dart';
import 'package:sapubersih/core/cleaner/cleaner_service.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/db/providers.dart';
import 'package:sapubersih/core/dev/dev_folder_detector.dart';
import 'package:sapubersih/core/junk/junk_categories.dart';
import 'package:sapubersih/core/junk/junk_scanner.dart';
import 'package:sapubersih/core/scanner/models.dart';
import 'package:sapubersih/core/update/update_checker.dart';
import 'package:sapubersih/features/dev/dev_controller.dart';
import 'package:sapubersih/features/junk/junk_controller.dart';
import 'package:sapubersih/features/scan/scan_controller.dart';
import 'package:sapubersih/features/update/update_controller.dart';

const _files = [
  FileEntry(path: r'C:\data\a.bin', size: 5000000, mtime: 0),
  FileEntry(path: r'C:\data\b.bin', size: 5000000, mtime: 0),
];

class _Scan extends ScanController {
  @override
  ScanState build() => const ScanState(
        roots: [r'C:\data'],
        phase: ScanPhase.done,
        files: _files,
        groups: [DuplicateGroup(hash: 'h', size: 5000000, files: _files)],
      );
}

class _Junk extends JunkController {
  @override
  JunkState build() => const JunkState(scanned: true, findings: [
        JunkFinding(
          spec: JunkSpec(id: 'temp', name: 'Temp', description: 'Temp', roots: []),
          items: [
            CleanItem(path: r'C:\t\x', size: 100, category: ItemCategory.duplicate)
          ],
        ),
      ]);
}

class _Dev extends DevController {
  @override
  DevState build() => const DevState(scanned: true, roots: [r'C:\code'], folders: [
        DevFolder(
          path: r'C:\code\app\node_modules',
          projectPath: r'C:\code\app',
          kind: 'Node',
          hint: 'npm install',
          size: 1000,
          modified: 0,
          status: DevStatus.safe,
        ),
      ]);
}

void main() {
  // Flutter asserts in debug when a coloured box hides a tile's ink.
  testWidgets('pages with list rows raise no errors', (tester) async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    db.recordSession(const CleanReport(
      mode: CleanMode.simulate,
      processed: [
        CleanItem(path: r'C:\t\x', size: 100, category: ItemCategory.duplicate)
      ],
      blocked: [],
      failed: [],
    ));
    db.addExclusion(r'C:\keep');
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        scanControllerProvider.overrideWith(_Scan.new),
        junkControllerProvider.overrideWith(_Junk.new),
        devControllerProvider.overrideWith(_Dev.new),
        updateCheckerProvider.overrideWithValue(
            UpdateChecker(fetch: (_) async => (status: 404, body: '{}'))),
      ],
      child: const SapuBersihApp(),
    ));
    await tester.pump();

    final failed = <String>[];
    for (final page in [
      'Duplikat',
      'Sampah',
      'Proyek Dev',
      'File Besar',
      'Riwayat',
      'Pengaturan',
    ]) {
      await tester.tap(find.text(page).first);
      await tester.pump(const Duration(milliseconds: 400));
      if (page == 'Riwayat') {
        await tester.tap(find.byType(ExpansionTile).first);
        await tester.pump(const Duration(milliseconds: 400));
      }
      if (tester.takeException() != null) failed.add(page);
    }
    expect(failed, isEmpty);
  });
}
