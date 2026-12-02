import 'dart:io';

import 'package:path/path.dart' as p;

/// Result of a safety check on a path.
class SafetyVerdict {
  const SafetyVerdict.allowed()
      : allowed = true,
        reason = null;
  const SafetyVerdict.blocked(this.reason) : allowed = false;

  final bool allowed;
  final String? reason;

  @override
  String toString() => allowed ? 'allowed' : 'blocked: $reason';
}

/// Hard safety rules. Anything blocked here is never scanned or deleted,
/// no matter what the user selects.
class SafetyRules {
  SafetyRules({
    Iterable<String> exclusions = const [],
    Iterable<String>? allowUnder,
    this.resolveLink = _defaultResolveLink,
  })  : _exclusions = exclusions.map(normalize).toSet(),
        _allowUnder = (allowUnder ?? defaultJunkAllowList()).map(normalize).toSet();

  /// Resolves symlinks / junctions. Injectable so tests need no real links.
  final String Function(String path) resolveLink;
  final Set<String> _exclusions;

  /// Narrow folders that are allowed even though a system rule covers them
  /// (for example the Windows Temp folder). Anything outside them stays blocked.
  final Set<String> _allowUnder;

  static final p.Context _win = p.Context(style: p.Style.windows);

  static final List<RegExp> _blockedPatterns = [
    // Drive roots: c:
    RegExp(r'^[a-z]:$'),
    // Windows directory and system folders on any drive.
    RegExp(r'^[a-z]:\\windows(\\|$)'),
    RegExp(r'^[a-z]:\\program files( \(x86\))?(\\|$)'),
    RegExp(r'^[a-z]:\\programdata(\\|$)'),
    RegExp(r'^[a-z]:\\system volume information(\\|$)'),
    RegExp(r'^[a-z]:\\recovery(\\|$)'),
    RegExp(r'^[a-z]:\\boot(\\|$)'),
    // The users folder itself and a profile root (not folders inside it).
    RegExp(r'^[a-z]:\\users$'),
    RegExp(r'^[a-z]:\\users\\[^\\]+$'),
    // Windows internals inside AppData.
    RegExp(r'^[a-z]:\\users\\[^\\]+\\appdata\\local\\microsoft\\windows(\\|$)'),
    RegExp(r'^[a-z]:\\users\\[^\\]+\\appdata\\roaming\\microsoft(\\|$)'),
  ];

  /// Lower-cases, normalizes and strips the trailing separator.
  static String normalize(String path) {
    var n = _win.normalize(path).toLowerCase().replaceAll('/', r'\');
    while (n.length > 3 && n.endsWith(r'\')) {
      n = n.substring(0, n.length - 1);
    }
    // 'c:\' becomes 'c:' so the drive-root pattern matches.
    if (RegExp(r'^[a-z]:\\$').hasMatch(n)) n = n.substring(0, 2);
    return n;
  }

  static String _defaultResolveLink(String path) {
    try {
      if (FileSystemEntity.isLinkSync(path)) {
        return Link(path).resolveSymbolicLinksSync();
      }
    } on FileSystemException {
      // Unresolvable link: keep the original path.
    }
    return path;
  }

  /// True when [child] is [root] or lives under it.
  static bool isUnder(String child, String root) {
    final c = normalize(child);
    final r = normalize(root);
    return c == r || c.startsWith(r.endsWith(r'\') ? r : '$r\\');
  }

  bool _inAllowList(String n) {
    for (final a in _allowUnder) {
      if (n == a || n.startsWith('$a\\')) return true;
    }
    return false;
  }

  SafetyVerdict _checkNormalized(String n) {
    if (!_inAllowList(n)) {
      for (final re in _blockedPatterns) {
        if (re.hasMatch(n)) {
          return const SafetyVerdict.blocked('Folder sistem dilindungi');
        }
      }
    }
    for (final ex in _exclusions) {
      if (n == ex || n.startsWith('$ex\\')) {
        return const SafetyVerdict.blocked('Folder ada di daftar pengecualian');
      }
    }
    return const SafetyVerdict.allowed();
  }

  /// Checks whether [path] may be scanned or deleted.
  ///
  /// [scanRoot], when given, is the folder the user chose; a path that
  /// escapes it (through `..` or a link) is rejected.
  SafetyVerdict check(String path, {String? scanRoot}) {
    if (path.trim().isEmpty) return const SafetyVerdict.blocked('Path kosong');
    if (!_win.isAbsolute(path)) {
      return const SafetyVerdict.blocked('Path harus absolut');
    }
    final segments = path.split(RegExp(r'[\\/]'));
    if (segments.contains('..')) {
      return const SafetyVerdict.blocked('Path mengandung ..');
    }
    final n = normalize(path);
    final direct = _checkNormalized(n);
    if (!direct.allowed) return direct;

    final resolved = normalize(resolveLink(path));
    if (resolved != n) {
      final viaLink = _checkNormalized(resolved);
      if (!viaLink.allowed) {
        return SafetyVerdict.blocked(
            'Link menunjuk ke lokasi terlarang (${viaLink.reason})');
      }
    }
    if (scanRoot != null && !isUnder(resolved, scanRoot)) {
      return const SafetyVerdict.blocked(
          'Path keluar dari folder yang dipindai');
    }
    return const SafetyVerdict.allowed();
  }

  bool isAllowed(String path, {String? scanRoot}) =>
      check(path, scanRoot: scanRoot).allowed;
}

/// System sub-folders that only hold disposable cache files. They are the
/// only places under protected roots that cleaning may touch.
List<String> defaultJunkAllowList({Map<String, String>? env}) {
  final e = env ?? Platform.environment;
  final windir = e['SystemRoot'] ?? e['WINDIR'] ?? r'C:\Windows';
  final local = e['LOCALAPPDATA'];
  return [
    '$windir\\Temp',
    '$windir\\SoftwareDistribution\\Download',
    if (local != null) '$local\\Microsoft\\Windows\\Explorer',
  ];
}
