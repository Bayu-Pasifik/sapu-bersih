import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/app.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/db/providers.dart';
import 'package:sapubersih/core/update/update_checker.dart';
import 'package:sapubersih/features/update/update_controller.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, {double textScale = 1.0}) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        updateCheckerProvider.overrideWithValue(
            UpdateChecker(fetch: (_) async => (status: 404, body: '{}'))),
      ],
      child: const SapuBersihApp(),
    ));
    await tester.pump();
  }

  const idLabels = [
    'Beranda',
    'Duplikat',
    'Sampah',
    'Proyek Dev',
    'File Besar',
    'Riwayat',
    'Pengaturan',
  ];
  const enLabels = [
    'Home',
    'Duplicates',
    'Junk',
    'Dev projects',
    'Large files',
    'History',
    'Settings',
  ];

  testWidgets('Indonesian is the default language', (tester) async {
    await pumpApp(tester);
    for (final label in idLabels) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Pindai Cepat'), findsOneWidget);
  });

  testWidgets('English strings appear when the language setting is en', (tester) async {
    db.setSetting('language', 'en');
    await pumpApp(tester);
    for (final label in enLabels) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Quick Scan'), findsOneWidget);
    expect(find.text('Pindai Cepat'), findsNothing);
  });

  for (final scale in [1.0, 1.5]) {
    for (final lang in ['id', 'en']) {
      testWidgets('every page lays out without overflow at ${scale}x text ($lang)',
          (tester) async {
        db.setSetting('language', lang);
        await pumpApp(tester, textScale: scale);
        final labels = lang == 'id' ? idLabels : enLabels;
        for (final label in labels) {
          await tester.tap(find.text(label).first);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          expect(tester.takeException(), isNull, reason: 'page $label at ${scale}x');
        }
      });
    }
  }

  testWidgets('dark theme builds every page', (tester) async {
    db.setSetting('theme', 'dark');
    await pumpApp(tester);
    for (final label in idLabels) {
      await tester.tap(find.text(label).first);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  testWidgets('settings: switching language updates the UI immediately', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Pengaturan').first);
    await tester.pump();
    await tester.tap(find.text('English'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Settings'), findsWidgets);
    expect(db.getSetting('language'), 'en');
  });
}
