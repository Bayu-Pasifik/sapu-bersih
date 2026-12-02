import 'dart:io';
import 'dart:isolate';

import '../cleaner/cleaner_service.dart';
import '../cleaner/safety_rules.dart';
import 'junk_categories.dart';

/// Candidates found for one category.
class JunkFinding {
  const JunkFinding({required this.spec, required this.items, this.bytes = 0});

  final JunkSpec spec;
  final List<CleanItem> items;

  /// Total size. For the Recycle Bin there are no items, only this number.
  final int bytes;

  int get itemBytes => items.fold(0, (a, i) => a + i.size);
  int get totalBytes => spec.special == null ? itemBytes : bytes;
}

/// Size of a file or folder, ignoring anything unreadable.
int entitySize(String path) {
  try {
    final type = FileSystemEntity.typeSync(path, followLinks: false);
    if (type == FileSystemEntityType.file) return File(path).lengthSync();
    if (type != FileSystemEntityType.directory) return 0;
    var sum = 0;
    for (final e in Directory(path).listSync(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          sum += e.lengthSync();
        } on FileSystemException {
          // locked or removed meanwhile
        }
      }
    }
    return sum;
  } on FileSystemException {
    return 0;
  }
}

/// Scans [specs] for removable children. Pure dart:io, safe to run in an isolate.
///
/// [now] is injectable for tests. Candidates rejected by [rules] are dropped.
List<JunkFinding> scanJunkSync(
  List<JunkSpec> specs, {
  SafetyRules? rules,
  DateTime? now,
  int Function(String path)? sizeOf,
}) {
  final safety = rules ?? SafetyRules();
  final clock = now ?? DateTime.now();
  final size = sizeOf ?? entitySize;
  final out = <JunkFinding>[];

  for (final spec in specs) {
    if (spec.special != null) {
      out.add(JunkFinding(spec: spec, items: const []));
      continue;
    }
    final re = spec.namePattern == null
        ? null
        : RegExp(spec.namePattern!, caseSensitive: false);
    final items = <CleanItem>[];
    for (final root in spec.roots) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      List<FileSystemEntity> children;
      try {
        children = dir.listSync(followLinks: false);
      } on FileSystemException {
        continue;
      }
      for (final child in children) {
        if (child is Link) continue;
        final name = child.path.split(r'\').last;
        if (re != null && !re.hasMatch(name)) continue;
        if (!safety.isAllowed(child.path)) continue;
        if (spec.minAgeHours > 0) {
          try {
            final age = clock.difference(child.statSync().modified);
            if (age.inHours < spec.minAgeHours) continue;
          } on FileSystemException {
            continue;
          }
        }
        items.add(CleanItem(
          path: child.path,
          size: size(child.path),
          category: ItemCategory.junk,
          permanent: spec.permanent,
        ));
      }
    }
    out.add(JunkFinding(spec: spec, items: items));
  }
  return out;
}

/// Same as [scanJunkSync] but off the UI thread.
Future<List<JunkFinding>> scanJunk(List<JunkSpec> specs, {List<String> exclusions = const []}) {
  return Isolate.run(() => scanJunkSync(specs, rules: SafetyRules(exclusions: exclusions)));
}
