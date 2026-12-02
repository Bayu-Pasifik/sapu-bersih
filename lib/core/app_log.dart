import 'dart:io';

/// Small file logger with daily files and size/age rotation.
///
/// - one file per day: `sapubersih-2026-12-02.log`
/// - a file over [maxBytes] is renamed to `.1.log` (an older `.1.log` is replaced)
/// - files older than [keepDays] days are deleted on start
///
/// Never throws: a logger must not be the reason the app fails.
class AppLog {
  AppLog(this.dir, {this.maxBytes = 1024 * 1024, this.keepDays = 7, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _prune();
  }

  final String dir;
  final int maxBytes;
  final int keepDays;
  final DateTime Function() _clock;

  static AppLog? instance;

  String get currentPath => '$dir\\sapubersih-${_day(_clock())}.log';

  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void info(String message) => _write('INFO', message);

  void warn(String message) => _write('WARN', message);

  void error(Object error, [StackTrace? stack]) =>
      _write('ERROR', '$error${stack == null ? '' : '\n$stack'}');

  void _write(String level, String message) {
    try {
      final d = Directory(dir);
      if (!d.existsSync()) d.createSync(recursive: true);
      final file = File(currentPath);
      if (file.existsSync() && file.lengthSync() > maxBytes) {
        final rolled = File('$dir\\sapubersih-${_day(_clock())}.1.log');
        if (rolled.existsSync()) rolled.deleteSync();
        file.renameSync(rolled.path);
      }
      final now = _clock();
      final stamp =
          '${_day(now)} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
      File(currentPath).writeAsStringSync('$stamp [$level] $message\n', mode: FileMode.append);
    } on Exception {
      // Logging must never throw.
    }
  }

  void _prune() {
    try {
      final d = Directory(dir);
      if (!d.existsSync()) return;
      final cutoff = _clock().subtract(Duration(days: keepDays));
      for (final e in d.listSync()) {
        if (e is File &&
            e.path.endsWith('.log') &&
            e.statSync().modified.isBefore(cutoff)) {
          e.deleteSync();
        }
      }
    } on Exception {
      // Ignore: old logs are only clutter.
    }
  }
}
