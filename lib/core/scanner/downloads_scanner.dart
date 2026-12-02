import 'dart:io';
import 'dart:isolate';

import '../cleaner/cleaner_service.dart';
import '../cleaner/safety_rules.dart';

const oldDownloadExtensions = {'exe', 'msi', 'zip', 'iso', '7z', 'rar'};

/// Installers and archives in [folder] not touched for [olderThanDays] days.
///
/// Uses the later of modified and accessed time, since Windows often does not
/// update the access time. Only direct children are examined.
List<CleanItem> scanOldDownloadsSync(
  String folder, {
  int olderThanDays = 90,
  DateTime? now,
  SafetyRules? rules,
  Set<String> extensions = oldDownloadExtensions,
}) {
  final safety = rules ?? SafetyRules();
  final clock = now ?? DateTime.now();
  final dir = Directory(folder);
  if (!dir.existsSync() || !safety.isAllowed(folder)) return const [];

  final items = <CleanItem>[];
  List<FileSystemEntity> children;
  try {
    children = dir.listSync(followLinks: false);
  } on FileSystemException {
    return const [];
  }
  for (final e in children) {
    if (e is! File) continue;
    final name = e.path.split(r'\').last;
    final dot = name.lastIndexOf('.');
    if (dot < 0) continue;
    final ext = name.substring(dot + 1).toLowerCase();
    if (!extensions.contains(ext)) continue;
    if (!safety.isAllowed(e.path)) continue;
    try {
      final st = e.statSync();
      final last = st.accessed.isAfter(st.modified) ? st.accessed : st.modified;
      if (clock.difference(last).inDays < olderThanDays) continue;
      items.add(CleanItem(path: e.path, size: st.size, category: ItemCategory.download));
    } on FileSystemException {
      continue;
    }
  }
  items.sort((a, b) => b.size.compareTo(a.size));
  return items;
}

String defaultDownloadsFolder({Map<String, String>? env}) {
  final e = env ?? Platform.environment;
  final home = e['USERPROFILE'] ?? r'C:\Users\Default';
  return '$home\\Downloads';
}

Future<List<CleanItem>> scanOldDownloads(
  String folder, {
  int olderThanDays = 90,
  List<String> exclusions = const [],
}) =>
    Isolate.run(() => scanOldDownloadsSync(folder,
        olderThanDays: olderThanDays, rules: SafetyRules(exclusions: exclusions)));
