// ignore_for_file: deprecated_member_use
// window_manager 0.7 keeps the 0.5-style API in legacy.dart; same as rename-peek.

import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/legacy.dart';

import 'app.dart';
import 'core/app_log.dart';
import 'core/app_paths.dart';
import 'core/db/database.dart';
import 'core/db/providers.dart';
import 'core/error_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final log = AppLog(logDir());
  AppLog.instance = log;
  log.info('Aplikasi dimulai');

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
  final container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );

  // Every uncaught error is logged and surfaced as a banner instead of a crash.
  // Flutter reports errors in the middle of build and layout, where changing a
  // provider is not allowed, so the banner is updated afterwards.
  void showError(Object error) => scheduleMicrotask(
      () => container.read(lastErrorProvider.notifier).report(error));
  FlutterError.onError = (details) {
    log.error(details.exception, details.stack);
    showError(details.exception);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.error(error, stack);
    showError(error);
    return true;
  };

  runApp(UncontrolledProviderScope(
    container: container,
    child: const SapuBersihApp(),
  ));
}
