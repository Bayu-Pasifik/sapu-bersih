import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/app.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/db/providers.dart';
import 'package:sapubersih/core/update/update_checker.dart';
import 'package:sapubersih/features/update/update_controller.dart';

void main() {
  testWidgets('app shows the scan page and sidebar', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        updateCheckerProvider.overrideWithValue(
            UpdateChecker(fetch: (_) async => (status: 404, body: '{}'))),
      ],
      child: const SapuBersihApp(),
    ));
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Pindai Cepat'), findsOneWidget);
    expect(find.text('Duplikat'), findsWidgets);
  });
}
