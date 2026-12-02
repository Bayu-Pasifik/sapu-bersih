import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';

/// Choices offered in the UI.
const downloadDayOptions = [30, 60, 90, 180, 365];

/// Minimum file size to look at, in bytes. Smaller files are ignored by the
/// duplicate scan, which keeps results focused and fast.
const minSizeOptions = [1, 1024, 100 * 1024, 1024 * 1024];

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.languageCode = 'id',
    this.downloadDays = 90,
    this.minSizeBytes = 1,
    this.autoUpdateCheck = true,
  });

  final ThemeMode themeMode;

  /// `id` or `en`.
  final String languageCode;
  final int downloadDays;
  final int minSizeBytes;

  /// Ask GitHub for a newer release when the app starts.
  final bool autoUpdateCheck;

  Locale get locale => Locale(languageCode);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? languageCode,
    int? downloadDays,
    int? minSizeBytes,
    bool? autoUpdateCheck,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        languageCode: languageCode ?? this.languageCode,
        downloadDays: downloadDays ?? this.downloadDays,
        minSizeBytes: minSizeBytes ?? this.minSizeBytes,
        autoUpdateCheck: autoUpdateCheck ?? this.autoUpdateCheck,
      );
}

const _kTheme = 'theme';
const _kLang = 'language';
const _kDays = 'download_days';
const _kMinSize = 'min_size';
const _kAutoUpdate = 'auto_update_check';

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final db = ref.watch(databaseProvider);
    final s = db.allSettings();
    final days = int.tryParse(s[_kDays] ?? '');
    final minSize = int.tryParse(s[_kMinSize] ?? '');
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == s[_kTheme],
        orElse: () => ThemeMode.system,
      ),
      languageCode: s[_kLang] == 'en' ? 'en' : 'id',
      downloadDays: days != null && days > 0 ? days : 90,
      minSizeBytes: minSize != null && minSize >= 1 ? minSize : 1,
      autoUpdateCheck: s[_kAutoUpdate] != 'false',
    );
  }

  void setThemeMode(ThemeMode mode) {
    ref.read(databaseProvider).setSetting(_kTheme, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  void setLanguage(String code) {
    final safe = code == 'en' ? 'en' : 'id';
    ref.read(databaseProvider).setSetting(_kLang, safe);
    state = state.copyWith(languageCode: safe);
  }

  void setDownloadDays(int days) {
    ref.read(databaseProvider).setSetting(_kDays, '$days');
    state = state.copyWith(downloadDays: days);
  }

  void setAutoUpdateCheck(bool value) {
    ref.read(databaseProvider).setSetting(_kAutoUpdate, '$value');
    state = state.copyWith(autoUpdateCheck: value);
  }

  void setMinSize(int bytes) {
    ref.read(databaseProvider).setSetting(_kMinSize, '$bytes');
    state = state.copyWith(minSizeBytes: bytes);
  }
}
