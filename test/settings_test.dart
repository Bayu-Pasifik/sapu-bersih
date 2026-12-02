import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sapubersih/core/cleaner/safety_rules.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/db/providers.dart';
import 'package:sapubersih/features/scan/scan_controller.dart';
import 'package:sapubersih/features/settings/settings_controller.dart';

void main() {
  late AppDatabase db;
  ProviderContainer make() {
    final c = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    return c;
  }

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test('defaults when nothing is stored', () {
    final s = make().read(settingsProvider);
    expect(s.themeMode, ThemeMode.system);
    expect(s.languageCode, 'id');
    expect(s.downloadDays, 90);
    expect(s.minSizeBytes, 1);
  });

  test('changes persist and survive a new container', () {
    final c = make();
    final ctl = c.read(settingsProvider.notifier);
    ctl.setThemeMode(ThemeMode.dark);
    ctl.setLanguage('en');
    ctl.setDownloadDays(30);
    ctl.setMinSize(1024 * 1024);

    final again = make().read(settingsProvider);
    expect(again.themeMode, ThemeMode.dark);
    expect(again.languageCode, 'en');
    expect(again.downloadDays, 30);
    expect(again.minSizeBytes, 1024 * 1024);
  });

  test('garbage in storage falls back to defaults', () {
    db.setSetting('theme', 'neon');
    db.setSetting('language', 'xx');
    db.setSetting('download_days', '-5');
    db.setSetting('min_size', 'abc');
    final s = make().read(settingsProvider);
    expect(s.themeMode, ThemeMode.system);
    expect(s.languageCode, 'id');
    expect(s.downloadDays, 90);
    expect(s.minSizeBytes, 1);
  });

  test('unknown language code is stored as Indonesian', () {
    final c = make();
    c.read(settingsProvider.notifier).setLanguage('fr');
    expect(c.read(settingsProvider).languageCode, 'id');
  });

  test('exclusions feed the safety rules used by the cleaner', () {
    final c = make();
    expect(c.read(safetyRulesProvider).isAllowed(r'D:\Foto\a.jpg'), isTrue);
    c.read(exclusionsProvider.notifier).add(r'D:\Foto');
    expect(c.read(exclusionsProvider), [r'D:\Foto']);
    expect(c.read(safetyRulesProvider).isAllowed(r'D:\Foto\a.jpg'), isFalse);
    c.read(exclusionsProvider.notifier).remove(r'D:\Foto');
    expect(c.read(safetyRulesProvider).isAllowed(r'D:\Foto\a.jpg'), isTrue);
  });

  test('a scan root inside an exclusion is refused', () {
    final c = make();
    c.read(exclusionsProvider.notifier).add(r'D:\Foto');
    final scan = c.read(scanControllerProvider.notifier);
    scan.addRoot(r'D:\Foto\2024');
    expect(c.read(scanControllerProvider).roots, isEmpty);
    expect(c.read(scanControllerProvider).blockedCode, BlockCode.excluded);
  });
}
