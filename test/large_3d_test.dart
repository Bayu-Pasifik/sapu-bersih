import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/app.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/db/providers.dart';
import 'package:sapubersih/core/scanner/models.dart';
import 'package:sapubersih/core/update/update_checker.dart';
import 'package:sapubersih/features/scan/scan_controller.dart';
import 'package:sapubersih/features/update/update_controller.dart';
import 'package:sapubersih/shared/iso_treemap_widget.dart';

class _DoneScan extends ScanController {
  @override
  ScanState build() => ScanState(
        roots: const [r'C:\data'],
        phase: ScanPhase.done,
        files: [
          for (var i = 0; i < 80; i++)
            FileEntry(
                path: 'C:\\data\\dir${i % 9}\\sub${i % 4}\\file$i.mp4',
                size: (i + 1) * 1000000,
                mtime: 0),
        ],
      );
}

void main() {
  testWidgets('3D view survives hover, drag, drill down and view switches',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        scanControllerProvider.overrideWith(_DoneScan.new),
        updateCheckerProvider.overrideWithValue(
            UpdateChecker(fetch: (_) async => (status: 404, body: '{}'))),
      ],
      child: const SapuBersihApp(),
    ));
    await tester.pump();

    Future<void> step(String name) async {
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: name);
    }

    Future<void> tapText(String text) async {
      await tester.tap(find.text(text).first);
      await step('tap $text');
    }

    await tapText('File Besar');
    await tapText('3D');
    final area = tester.getRect(find.byType(IsoTreemap));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: area.center);
    for (var x = 40.0; x < area.width; x += 60) {
      for (var y = 40.0; y < area.height; y += 60) {
        await mouse.moveTo(area.topLeft + Offset(x, y));
        await step('hover $x $y');
      }
    }

    await tester.drag(find.byType(IsoTreemap), const Offset(180, 40));
    await step('drag');

    await tester.tapAt(area.center);
    await step('open 1');
    await tester.tapAt(area.center);
    await step('open 2');

    await tapText('Daftar');
    await tapText('Treemap');
    await tapText('3D');
    await tapText('Beranda');
    await tapText('File Besar');
    semantics.dispose();
  });
}
