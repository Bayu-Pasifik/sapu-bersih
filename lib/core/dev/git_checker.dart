import 'dart:io';

import 'dev_folder_detector.dart' show DevStatus;

/// Asks git whether a folder has changes that would be lost if removed.
///
/// Rules:
/// - no `.git` above the folder: safe (marker files already vouch for it)
/// - `git status --porcelain` prints anything for that path: dirty
///   (tracked changes, or untracked files that are not ignored)
/// - git missing or failing while a repo exists: unknown (treated as not removable)
class GitChecker {
  const GitChecker({this.runner = _runGit});

  /// Runs git with [args] in [workingDir]. Returns null when git cannot run.
  final Future<ProcessResult?> Function(List<String> args, String workingDir) runner;

  static Future<ProcessResult?> _runGit(List<String> args, String workingDir) async {
    try {
      return await Process.run('git', args, workingDirectory: workingDir);
    } on ProcessException {
      return null;
    }
  }

  /// Nearest ancestor (or self) that contains a `.git` entry, or null.
  static String? findRepoRoot(String path) {
    var dir = Directory(path).absolute.path;
    while (true) {
      if (FileSystemEntity.typeSync('$dir\\.git', followLinks: false) !=
          FileSystemEntityType.notFound) {
        return dir;
      }
      final parent = Directory(dir).parent.path;
      if (parent == dir) return null;
      dir = parent;
    }
  }

  Future<DevStatus> statusOf(String folder) async {
    final root = findRepoRoot(folder);
    if (root == null) return DevStatus.safe;

    final res = await runner(
      ['status', '--porcelain', '--', folder],
      root,
    );
    if (res == null || res.exitCode != 0) return DevStatus.unknown;
    final out = (res.stdout as String).trim();
    return out.isEmpty ? DevStatus.safe : DevStatus.dirty;
  }
}
