// ignore_for_file: avoid_print
// Read-only smoke check against this machine. Never deletes anything.
// Run: dart run tool/smoke.dart
import 'dart:io';

import 'package:sapubersih/core/dev/dev_folder_detector.dart';
import 'package:sapubersih/core/junk/junk_categories.dart';
import 'package:sapubersih/core/junk/junk_scanner.dart';
import 'package:sapubersih/core/scanner/downloads_scanner.dart';

String mb(int b) => '${(b / 1024 / 1024).toStringAsFixed(1)} MB';

Future<void> main() async {
  final sw = Stopwatch()..start();
  print('--- Junk ---');
  for (final f in scanJunkSync(defaultJunkSpecs())) {
    print('${f.spec.id.padRight(16)} ${f.items.length.toString().padLeft(4)} item  ${mb(f.itemBytes)}');
  }
  print('--- Old downloads (90d) ---');
  final dl = scanOldDownloadsSync(defaultDownloadsFolder());
  print('${dl.length} item, ${mb(dl.fold(0, (a, i) => a + i.size))}');
  print(r'--- Dev folders in D:\Coding\windows ---');
  final dev = await findDevFolders([r'D:\Coding\windows']);
  for (final d in dev.take(15)) {
    print('${d.status.name.padRight(8)} ${mb(d.size).padLeft(10)}  ${d.path}');
  }
  print('${dev.length} total, ${mb(dev.where((d) => d.removable).fold(0, (a, d) => a + d.size))} removable');
  print('done in ${sw.elapsed.inSeconds}s');
  exit(0);
}
