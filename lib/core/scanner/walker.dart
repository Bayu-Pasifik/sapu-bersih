import 'dart:io';

import '../cleaner/safety_rules.dart';
import 'models.dart';

typedef WalkProgress = void Function(int filesSeen, String currentDir);

/// Walks [roots] recursively and collects regular files.
///
/// - Folders blocked by [rules] are not entered.
/// - Links are never followed.
/// - Anything unreadable is recorded in [WalkResult.skippedPaths]
///   and the walk continues.
Future<WalkResult> walkFolders(
  List<String> roots, {
  SafetyRules? rules,
  int minSize = 1,
  bool Function()? isCancelled,
  WalkProgress? onProgress,
}) async {
  final safety = rules ?? SafetyRules();
  final files = <FileEntry>[];
  final skipped = <String>[];
  var cancelled = false;
  var lastReport = 0;

  for (final root in roots) {
    if (!safety.isAllowed(root)) {
      skipped.add(root);
      continue;
    }
    final pending = <String>[root];
    while (pending.isNotEmpty) {
      if (isCancelled?.call() ?? false) {
        cancelled = true;
        break;
      }
      final dir = pending.removeLast();
      try {
        await for (final entity in Directory(dir).list(followLinks: false)) {
          if (entity is Link) continue;
          if (entity is Directory) {
            if (safety.isAllowed(entity.path)) pending.add(entity.path);
            continue;
          }
          if (entity is File) {
            try {
              final st = entity.statSync();
              if (st.size >= minSize) {
                files.add(FileEntry(
                  path: entity.path,
                  size: st.size,
                  mtime: st.modified.millisecondsSinceEpoch,
                ));
              }
            } on FileSystemException {
              skipped.add(entity.path);
            }
          }
        }
      } on FileSystemException {
        skipped.add(dir);
      }
      if (onProgress != null && files.length - lastReport >= 500) {
        lastReport = files.length;
        onProgress(files.length, dir);
      }
    }
    if (cancelled) break;
  }
  onProgress?.call(files.length, '');
  return WalkResult(files: files, skippedPaths: skipped, cancelled: cancelled);
}
