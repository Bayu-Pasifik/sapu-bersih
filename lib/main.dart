// ignore_for_file: deprecated_member_use
// window_manager 0.7 keeps the 0.5-style API in legacy.dart; same as rename-peek.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/legacy.dart';

import 'app.dart';
import 'core/app_paths.dart';
import 'core/db/database.dart';
import 'core/db/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows) {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1180, 760),
      minimumSize: Size(960, 640),
      center: true,
      title: 'SapuBersih',
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }
  final db = AppDatabase.open(databasePath());
  runApp(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: const SapuBersihApp(),
  ));
}
