import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/settings/settings_controller.dart';
import 'features/shell/app_shell.dart';
import 'shared/theme.dart';

class SapuBersihApp extends ConsumerWidget {
  const SapuBersihApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'SapuBersih',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(settingsProvider).themeMode,
      home: const AppShell(),
    );
  }
}
