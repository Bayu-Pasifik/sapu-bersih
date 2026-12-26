import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/cleaner/recycle_bin.dart';

void main() {
  test('moving to the Recycle Bin does not block the calling isolate', () async {
    final dir = await Directory.systemTemp.createTemp('sb-bin-');
    for (var i = 0; i < 20; i++) {
      File('${dir.path}\\f$i.txt').writeAsStringSync('x');
    }
    var ticked = false;
    Timer.run(() => ticked = true);
    var tickedBeforeDone = false;
    final res = await WindowsRecycleBin().moveToRecycleBin([dir.path]).then((r) {
      tickedBeforeDone = ticked;
      return r;
    });
    expect(res.ok, isTrue, reason: 'error ${res.errorCode}');
    expect(dir.existsSync(), isFalse);
    expect(tickedBeforeDone, isTrue);
  }, skip: !Platform.isWindows);
}
