import 'dart:io';
import 'dart:isolate';

import '../cleaner/safety_rules.dart';
import '../junk/junk_scanner.dart' show entitySize;
import 'git_checker.dart';

/// One rule: a folder name that is safe to remove when a marker file sits
/// next to it (so we know it really is a build or dependency folder).
class DevRule {
  const DevRule({
    required this.folder,
    required this.kind,
    required this.markers,
    required this.hint,
  });

  final String folder;
  final String kind;

  /// File names; any one of them in the parent folder activates the rule.
  /// A marker starting with `*.` matches by extension.
  final List<String> markers;
  final String hint;
}

const devRules = <DevRule>[
  DevRule(
      folder: 'node_modules',
      kind: 'Node.js',
      markers: ['package.json'],
      hint: 'npm install'),
  DevRule(folder: '.next', kind: 'Next.js', markers: ['package.json'], hint: 'npm run build'),
  DevRule(folder: 'dist', kind: 'Node.js', markers: ['package.json'], hint: 'npm run build'),
  DevRule(folder: 'build', kind: 'Flutter', markers: ['pubspec.yaml'], hint: 'flutter build'),
  DevRule(
      folder: '.dart_tool',
      kind: 'Flutter/Dart',
      markers: ['pubspec.yaml'],
      hint: 'flutter pub get'),
  DevRule(
      folder: '.gradle',
      kind: 'Gradle',
      markers: ['build.gradle', 'build.gradle.kts', 'settings.gradle', 'settings.gradle.kts'],
      hint: 'gradle build'),
  DevRule(
      folder: 'build',
      kind: 'Gradle',
      markers: ['build.gradle', 'build.gradle.kts'],
      hint: 'gradle build'),
  DevRule(folder: 'target', kind: 'Rust', markers: ['Cargo.toml'], hint: 'cargo build'),
  DevRule(folder: '__pycache__', kind: 'Python', markers: ['*.py'], hint: 'dibuat otomatis'),
];

enum DevStatus {
  /// Safe to remove.
  safe,

  /// Git reports changes touching the folder.
  dirty,

  /// A `.git` exists but git could not answer, so we stay careful.
  unknown,
}

class DevFolder {
  const DevFolder({
    required this.path,
    required this.projectPath,
    required this.kind,
    required this.hint,
    required this.size,
    required this.modified,
    required this.status,
  });

  final String path;
  final String projectPath;
  final String kind;
  final String hint;
  final int size;
  final int modified;
  final DevStatus status;

  String get projectName => projectPath.split(r'\').last;
  bool get removable => status == DevStatus.safe;

  DevFolder withStatus(DevStatus s) => DevFolder(
        path: path,
        projectPath: projectPath,
        kind: kind,
        hint: hint,
        size: size,
        modified: modified,
        status: s,
      );
}

bool _hasMarker(Set<String> names, DevRule rule) {
  for (final m in rule.markers) {
    if (m.startsWith('*.')) {
      final ext = m.substring(1).toLowerCase();
      if (names.any((n) => n.toLowerCase().endsWith(ext))) return true;
    } else if (names.contains(m)) {
      return true;
    }
  }
  return false;
}

/// Finds removable dev folders under [roots].
///
/// A folder counts only when a project marker sits beside it. Matched folders
/// are not entered, and `.git` is skipped. [sizeOf] and [git] are injectable.
Future<List<DevFolder>> findDevFolders(
  List<String> roots, {
  SafetyRules? rules,
  GitChecker git = const GitChecker(),
  int Function(String path)? sizeOf,
  bool Function()? isCancelled,
}) async {
  final safety = rules ?? SafetyRules();
  final size = sizeOf ?? entitySize;
  final found = <DevFolder>[];

  for (final root in roots) {
    if (!safety.isAllowed(root)) continue;
    final pending = <String>[root];
    while (pending.isNotEmpty) {
      if (isCancelled?.call() ?? false) return found;
      final dir = pending.removeLast();
      List<FileSystemEntity> children;
      try {
        children = await Directory(dir).list(followLinks: false).toList();
      } on FileSystemException {
        continue;
      }
      final names = children.map((e) => e.path.split(r'\').last).toSet();
      final matchedNames = <String>{};

      for (final rule in devRules) {
        if (matchedNames.contains(rule.folder)) continue;
        if (!names.contains(rule.folder) || !_hasMarker(names, rule)) continue;
        final path = '$dir\\${rule.folder}';
        if (FileSystemEntity.typeSync(path, followLinks: false) !=
            FileSystemEntityType.directory) {
          continue;
        }
        if (!safety.isAllowed(path)) continue;
        matchedNames.add(rule.folder);
        final status = await git.statusOf(path);
        found.add(DevFolder(
          path: path,
          projectPath: dir,
          kind: rule.kind,
          hint: rule.hint,
          size: size(path),
          modified: Directory(path).statSync().modified.millisecondsSinceEpoch,
          status: status,
        ));
      }

      for (final child in children) {
        if (child is! Directory) continue;
        final name = child.path.split(r'\').last;
        if (name == '.git' || matchedNames.contains(name)) continue;
        if (!safety.isAllowed(child.path)) continue;
        pending.add(child.path);
      }
    }
  }
  found.sort((a, b) => b.size.compareTo(a.size));
  return found;
}

/// [findDevFolders] on a separate isolate.
Future<List<DevFolder>> findDevFoldersInBackground(List<String> roots,
        {List<String> exclusions = const []}) =>
    Isolate.run(() => findDevFolders(roots, rules: SafetyRules(exclusions: exclusions)));
