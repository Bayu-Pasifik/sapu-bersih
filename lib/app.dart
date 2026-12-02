import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/settings/settings_controller.dart';
import 'features/shell/app_shell.dart';
import 'l10n/gen/app_localizations.dart';
import 'shared/format.dart' as fmt;
import 'shared/theme.dart';

class SapuBersihApp extends ConsumerWidget {
  const SapuBersihApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    // Indonesian writes 3,4 GB; English writes 3.4 GB.
    fmt.decimalSeparator = settings.languageCode == 'en' ? '.' : ',';
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AppShell(),
    );
  }
}
