import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/db/database.dart';
import 'package:sapubersih/core/db/providers.dart';
import 'package:sapubersih/core/update/update_checker.dart';
import 'package:sapubersih/core/update/version.dart';
import 'package:sapubersih/features/settings/settings_controller.dart';
import 'package:sapubersih/features/update/update_controller.dart';

UpdateChecker checker(int status, Object body, {String current = '1.0.0'}) => UpdateChecker(
      current: current,
      fetch: (_) async => (status: status, body: body is String ? body : jsonEncode(body)),
    );

Map<String, Object> release(String tag, {List<Map<String, String>> assets = const []}) => {
      'tag_name': tag,
      'html_url': 'https://github.com/Bayu-Pasifik/sapu-bersih/releases/tag/$tag',
      'body': 'notes',
      'assets': assets,
    };

void main() {
  test('appVersion matches pubspec.yaml', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    final v = SemVer.tryParse(line.substring('version:'.length).trim());
    expect(v, SemVer.tryParse(appVersion));
  });

  group('SemVer', () {
    test('parses common forms', () {
      expect(SemVer.tryParse('v1.2.3').toString(), '1.2.3');
      expect(SemVer.tryParse('1.2').toString(), '1.2.0');
      expect(SemVer.tryParse('1.0.0+5').toString(), '1.0.0');
      expect(SemVer.tryParse('2.0.0-rc.1').toString(), '2.0.0-rc.1');
      expect(SemVer.tryParse('nightly'), isNull);
      expect(SemVer.tryParse(''), isNull);
    });

    test('orders numerically, not as text', () {
      expect(SemVer.tryParse('1.10.0')! > SemVer.tryParse('1.9.9')!, isTrue);
      expect(SemVer.tryParse('2.0.0')! > SemVer.tryParse('1.99.99')!, isTrue);
      expect(SemVer.tryParse('1.0.0')! > SemVer.tryParse('1.0.0')!, isFalse);
    });

    test('a release is newer than its pre-release', () {
      expect(SemVer.tryParse('1.0.0')! > SemVer.tryParse('1.0.0-rc.1')!, isTrue);
      expect(SemVer.tryParse('1.0.0-rc.2')! > SemVer.tryParse('1.0.0-rc.1')!, isTrue);
      expect(SemVer.tryParse('1.0.0-rc.10')! > SemVer.tryParse('1.0.0-rc.9')!, isTrue);
    });
  });

  group('UpdateChecker', () {
    test('newer release is reported with installer link', () async {
      final r = await checker(200, release('v1.1.0', assets: [
        {'name': 'SapuBersih-1.1.0-portable.zip', 'browser_download_url': 'https://x/z.zip'},
        {'name': 'SapuBersih-Setup-1.1.0.exe', 'browser_download_url': 'https://x/s.exe'},
      ])).check();
      expect(r, isA<UpdateAvailable>());
      final a = r as UpdateAvailable;
      expect(a.version, '1.1.0');
      expect(a.installerUrl, 'https://x/s.exe');
      expect(a.pageUrl, startsWith('https://github.com/'));
    });

    test('same or older release is up to date', () async {
      expect(await checker(200, release('v1.0.0')).check(), isA<UpToDate>());
      expect(await checker(200, release('v0.9.0')).check(), isA<UpToDate>());
    });

    test('no releases yet (404) is up to date, not an error', () async {
      expect(await checker(404, '{}').check(), isA<UpToDate>());
    });

    test('server errors, bad JSON and bad tags are failures', () async {
      expect(await checker(500, '').check(), isA<UpdateFailed>());
      expect(await checker(200, 'not json').check(), isA<UpdateFailed>());
      expect(await checker(200, release('nightly')).check(), isA<UpdateFailed>());
      expect(await checker(200, '[]').check(), isA<UpdateFailed>());
    });

    test('network exception becomes a failure', () async {
      final c = UpdateChecker(fetch: (_) async => throw const SocketException('offline'));
      expect(await c.check(), isA<UpdateFailed>());
    });

    test('foreign release page URL falls back to the releases page', () async {
      final json = release('v2.0.0')..['html_url'] = 'https://evil.example/x';
      final a = await checker(200, json).check() as UpdateAvailable;
      expect(a.pageUrl, releasesPage);
    });
  });

  group('UpdateController', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase.inMemory());
    tearDown(() => db.close());

    ProviderContainer make(UpdateChecker c) => ProviderContainer(overrides: [
          databaseProvider.overrideWithValue(db),
          updateCheckerProvider.overrideWithValue(c),
        ]);

    test('auto check shows banner state, dismiss hides it', () async {
      final container = make(checker(200, release('v1.2.0')));
      addTearDown(container.dispose);
      final ctl = container.read(updateControllerProvider.notifier);
      await ctl.autoCheckOnce();
      expect(container.read(updateControllerProvider).available?.version, '1.2.0');
      ctl.dismiss();
      expect(container.read(updateControllerProvider).available, isNull);
    });

    test('auto check stays silent on failure and respects the setting', () async {
      final failing = make(checker(500, ''));
      addTearDown(failing.dispose);
      await failing.read(updateControllerProvider.notifier).autoCheckOnce();
      expect(failing.read(updateControllerProvider).result, isNull);

      db.setSetting('auto_update_check', 'false');
      var calls = 0;
      final off = make(UpdateChecker(fetch: (_) async {
        calls++;
        return (status: 404, body: '{}');
      }));
      addTearDown(off.dispose);
      expect(off.read(settingsProvider).autoUpdateCheck, isFalse);
      await off.read(updateControllerProvider.notifier).autoCheckOnce();
      expect(calls, 0);
    });

    test('manual check always reports, even when up to date or failing', () async {
      final container = make(checker(200, release('v1.0.0')));
      addTearDown(container.dispose);
      await container.read(updateControllerProvider.notifier).checkNow();
      final s = container.read(updateControllerProvider);
      expect(s.checking, isFalse);
      expect(s.result, isA<UpToDate>());
    });

    test('openReleaseUrl refuses non-GitHub and non-https links', () async {
      expect(await openReleaseUrl('http://github.com/x'), isFalse);
      expect(await openReleaseUrl('https://evil.example/x'), isFalse);
      expect(await openReleaseUrl('file:///C:/Windows/System32/calc.exe'), isFalse);
    });
  });
}
