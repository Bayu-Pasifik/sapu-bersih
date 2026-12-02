import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/cleaner/cleaner_service.dart';
import 'package:sapubersih/core/cleaner/recycle_bin.dart';
import 'package:sapubersih/core/cleaner/safety_rules.dart';

class FakeBin implements RecycleBin {
  final List<List<String>> calls = [];
  bool fail = false;

  @override
  Future<RecycleResult> moveToRecycleBin(List<String> paths) async {
    calls.add(paths);
    if (fail) return const RecycleResult(ok: false, errorCode: 5);
    for (final p in paths) {
      File(p).deleteSync();
    }
    return const RecycleResult(ok: true);
  }
}

void main() {
  late Directory tmp;
  late FakeBin bin;
  late CleanerService service;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('sapu_clean_');
    bin = FakeBin();
    service = CleanerService(rules: SafetyRules(), recycleBin: bin);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  CleanItem item(String name, {bool permanent = false}) {
    final f = File('${tmp.path}\\$name')..writeAsStringSync('data');
    return CleanItem(
        path: f.path,
        size: 4,
        category: ItemCategory.duplicate,
        permanent: permanent);
  }

  test('simulation changes nothing on disk', () async {
    final a = item('a.txt');
    final r = await service.run([a]);
    expect(r.mode, CleanMode.simulate);
    expect(r.processed, hasLength(1));
    expect(r.touchedDisk, isFalse);
    expect(File(a.path).existsSync(), isTrue);
    expect(bin.calls, isEmpty);
  });

  test('clean moves files through the recycle bin', () async {
    final a = item('a.txt'), b = item('b.txt');
    final r = await service.run([a, b], mode: CleanMode.clean);
    expect(r.processed, hasLength(2));
    expect(r.bytes, 8);
    expect(File(a.path).existsSync(), isFalse);
  });

  test('blocked and missing paths are refused and never reach the bin', () async {
    final good = item('a.txt');
    const sys = CleanItem(
        path: r'C:\Windows\System32\cmd.exe', size: 1, category: ItemCategory.junk);
    final ghost = CleanItem(
        path: '${tmp.path}\\ghost.txt', size: 1, category: ItemCategory.junk);
    final r = await service.run([good, sys, ghost], mode: CleanMode.clean);
    expect(r.processed.map((e) => e.path), [good.path]);
    expect(r.blocked, hasLength(2));
    expect(bin.calls.expand((c) => c), isNot(contains(sys.path)));
  });

  test('duplicate paths in the request are processed once', () async {
    final a = item('a.txt');
    final r = await service.run([a, a], mode: CleanMode.clean);
    expect(r.processed, hasLength(1));
  });

  test('bin failure marks items as failed, nothing is deleted', () async {
    bin.fail = true;
    final a = item('a.txt');
    final r = await service.run([a], mode: CleanMode.clean);
    expect(r.failed, hasLength(1));
    expect(r.processed, isEmpty);
    expect(File(a.path).existsSync(), isTrue);
  });

  test('permanent items skip the bin but still obey safety rules', () async {
    final a = item('a.txt', permanent: true);
    const sys = CleanItem(
        path: r'C:\Windows\notepad.exe',
        size: 1,
        category: ItemCategory.junk,
        permanent: true);
    final r = await service.run([a, sys], mode: CleanMode.clean);
    expect(File(a.path).existsSync(), isFalse);
    expect(bin.calls, isEmpty);
    expect(r.blocked, hasLength(1));
  });

  test('large requests are sent in batches', () async {
    final small = CleanerService(
        rules: SafetyRules(), recycleBin: bin, batchSize: 2);
    final items = [for (var i = 0; i < 5; i++) item('f$i.txt')];
    await small.run(items, mode: CleanMode.clean);
    expect(bin.calls.map((c) => c.length), [2, 2, 1]);
  });

  test('real Recycle Bin removes a temp file (Windows)', () async {
    final real = CleanerService(rules: SafetyRules());
    final a = item('real.txt');
    final r = await real.run([a], mode: CleanMode.clean);
    expect(r.failed, isEmpty);
    expect(File(a.path).existsSync(), isFalse);
  }, skip: !Platform.isWindows);
}
