import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/app_log.dart';
import 'package:sapubersih/core/app_paths.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('sapu_log_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('writes timestamped lines to a daily file', () {
    final log = AppLog(tmp.path, clock: () => DateTime(2026, 12, 2, 8, 5, 9));
    log.info('halo');
    log.error('boom', StackTrace.fromString('frame1'));
    final text = File('${tmp.path}\\sapubersih-2026-12-02.log').readAsStringSync();
    expect(text, contains('2026-12-02 08:05:09 [INFO] halo'));
    expect(text, contains('[ERROR] boom\nframe1'));
  });

  test('rolls a big file over once and keeps writing', () {
    final log = AppLog(tmp.path, maxBytes: 100, clock: () => DateTime(2026, 1, 1));
    for (var i = 0; i < 20; i++) {
      log.info('x' * 30);
    }
    final names = tmp.listSync().map((e) => e.path.split(r'\').last).toList()..sort();
    expect(names, contains('sapubersih-2026-01-01.log'));
    expect(names, contains('sapubersih-2026-01-01.1.log'));
    expect(names.length, 2);
  });

  test('old files are pruned, recent ones stay', () {
    final old = File('${tmp.path}\\old.log')..writeAsStringSync('x');
    old.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 30)));
    File('${tmp.path}\\fresh.log').writeAsStringSync('x');
    File('${tmp.path}\\notes.txt').writeAsStringSync('x');
    old.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 30)));
    AppLog(tmp.path);
    expect(File('${tmp.path}\\old.log').existsSync(), isFalse);
    expect(File('${tmp.path}\\fresh.log').existsSync(), isTrue);
    expect(File('${tmp.path}\\notes.txt').existsSync(), isTrue);
  });

  test('never throws, even when the folder is not usable', () {
    final blocker = File('${tmp.path}\\afile')..writeAsStringSync('x');
    final log = AppLog('${blocker.path}\\sub');
    expect(() => log.error('still fine'), returnsNormally);
  });

  test('app paths are built under LOCALAPPDATA', () {
    final env = {'LOCALAPPDATA': r'C:\Users\a\AppData\Local'};
    expect(appDataDir(env: env), r'C:\Users\a\AppData\Local\SapuBersih');
    expect(databasePath(env: env), r'C:\Users\a\AppData\Local\SapuBersih\sapubersih.db');
    expect(logDir(env: env), r'C:\Users\a\AppData\Local\SapuBersih\logs');
  });
}
