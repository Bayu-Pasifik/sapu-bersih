import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/update/update_installer.dart';
import 'package:sapubersih/core/update/version.dart';

const _name = 'SapuBersih-Setup-9.9.9.exe';
const _url = '$releasesPage/download/v9.9.9/$_name';
const _sumsUrl = '$releasesPage/download/v9.9.9/SHA256SUMS.txt';

void main() {
  late Directory temp;
  setUp(() async => temp = await Directory.systemTemp.createTemp('upd-test-'));
  tearDown(() => temp.delete(recursive: true));

  final bytes = utf8.encode('pretend installer');

  UpdateInstaller installer(String sums) => UpdateInstaller(
        tempDir: temp.path,
        download: (uri) async {
          final body = uri.path.endsWith('.txt') ? utf8.encode(sums) : bytes;
          return (length: body.length, body: Stream.value(body));
        },
      );

  Future<File> fetch(String sums, {String url = _url}) =>
      installer(sums).fetch(installerUrl: url, checksumsUrl: _sumsUrl);

  test('keeps an installer whose checksum matches', () async {
    final file = await fetch('${sha256.convert(bytes)}  $_name\r\n');
    expect(await file.readAsBytes(), bytes);
  });

  test('deletes an installer whose checksum differs', () async {
    await expectLater(fetch('${'0' * 64}  $_name\n'), throwsFormatException);
    expect(temp.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('refuses an unlisted file and addresses outside the releases', () async {
    await expectLater(fetch(''), throwsFormatException);
    for (final url in [
      'https://evil.example/$_name',
      'http://github.com/Bayu-Pasifik/sapu-bersih/releases/download/v9/$_name',
      'https://github.com/someone/else/releases/download/v9/$_name',
    ]) {
      await expectLater(fetch('', url: url), throwsFormatException, reason: url);
    }
  });

  test('a folder without the uninstaller cannot be updated in place', () {
    expect(UpdateInstaller(appDir: temp.path).canInstall, isFalse);
  });
}
