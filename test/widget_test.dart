import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/app.dart';

void main() {
  testWidgets('app shows the scan page and sidebar', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: SapuBersihApp()));
    expect(find.text('Pindai folder'), findsOneWidget);
    expect(find.text('Duplikat'), findsOneWidget);
    expect(find.text('Belum ada folder. Tambah satu untuk mulai.'), findsOneWidget);
  });
}
