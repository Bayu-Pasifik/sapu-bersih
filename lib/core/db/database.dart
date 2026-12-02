import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import '../cleaner/cleaner_service.dart';
import '../scanner/models.dart';

/// One row of the cleaning history.
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.startedAt,
    required this.mode,
    required this.filesCount,
    required this.bytesFreed,
  });

  final int id;

  /// Milliseconds since epoch.
  final int startedAt;

  /// `simulate` or `clean`.
  final String mode;
  final int filesCount;
  final int bytesFreed;

  bool get isSimulation => mode == 'simulate';
}

class SessionItemRecord {
  const SessionItemRecord({
    required this.path,
    required this.size,
    required this.category,
    required this.deleted,
  });

  final String path;
  final int size;
  final String category;
  final bool deleted;
}

/// Local SQLite storage: hash cache, history, exclusions and settings.
class AppDatabase {
  AppDatabase._(this._db) {
    _migrate();
  }

  /// Opens (and creates) the database file at [path].
  factory AppDatabase.open(String path) {
    final dir = File(path).parent;
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return AppDatabase._(sqlite3.open(path));
  }

  factory AppDatabase.inMemory() => AppDatabase._(sqlite3.openInMemory());

  final Database _db;

  static const schemaVersion = 1;

  int get version => _db.select('PRAGMA user_version').first.values.first as int;

  void _migrate() {
    var v = version;
    if (v < 1) {
      _db.execute('''
        CREATE TABLE file_cache (
          path TEXT PRIMARY KEY,
          size INTEGER NOT NULL,
          mtime INTEGER NOT NULL,
          partial_hash TEXT,
          full_hash TEXT
        );
        CREATE TABLE sessions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          started_at INTEGER NOT NULL,
          mode TEXT NOT NULL,
          files_count INTEGER NOT NULL,
          bytes_freed INTEGER NOT NULL
        );
        CREATE TABLE session_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          session_id INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
          path TEXT NOT NULL,
          size INTEGER NOT NULL,
          category TEXT NOT NULL,
          deleted INTEGER NOT NULL DEFAULT 0
        );
        CREATE INDEX idx_items_session ON session_items(session_id);
        CREATE TABLE exclusions (path TEXT PRIMARY KEY);
        CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL);
      ''');
      v = 1;
    }
    _db.execute('PRAGMA user_version = $v');
    _db.execute('PRAGMA foreign_keys = ON');
  }

  void close() => _db.close();

  // --- Hash cache ----------------------------------------------------------

  /// Cached hashes for files under any of [roots]. Stale entries are filtered
  /// by the finder itself (size and mtime must still match).
  Map<String, CachedHash> loadHashCache(List<String> roots) {
    final out = <String, CachedHash>{};
    final stmt = _db.prepare(
        "SELECT path, size, mtime, partial_hash, full_hash FROM file_cache WHERE path LIKE ? ESCAPE '!'");
    try {
      for (final root in roots) {
        final prefix = _likeEscape(root.endsWith(r'\') ? root : '$root\\');
        for (final row in stmt.select(['$prefix%'])) {
          out[row['path'] as String] = CachedHash(
            size: row['size'] as int,
            mtime: row['mtime'] as int,
            partial: row['partial_hash'] as String?,
            full: row['full_hash'] as String?,
          );
        }
      }
    } finally {
      stmt.close();
    }
    return out;
  }

  void saveHashes(Map<String, CachedHash> hashes) {
    if (hashes.isEmpty) return;
    final stmt = _db.prepare('''
      INSERT INTO file_cache (path, size, mtime, partial_hash, full_hash)
      VALUES (?, ?, ?, ?, ?)
      ON CONFLICT(path) DO UPDATE SET
        size = excluded.size,
        mtime = excluded.mtime,
        partial_hash = excluded.partial_hash,
        full_hash = excluded.full_hash
    ''');
    _db.execute('BEGIN');
    try {
      hashes.forEach((path, h) {
        stmt.execute([path, h.size, h.mtime, h.partial, h.full]);
      });
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    } finally {
      stmt.close();
    }
  }

  int get cacheCount =>
      _db.select('SELECT COUNT(*) AS n FROM file_cache').first['n'] as int;

  void clearHashCache() => _db.execute('DELETE FROM file_cache');

  static String _likeEscape(String s) => s
      .replaceAll('!', '!!')
      .replaceAll('%', '!%')
      .replaceAll('_', '!_');

  // --- History -------------------------------------------------------------

  /// Records a finished cleaning run. Nothing is stored for empty runs.
  int? recordSession(CleanReport report, {DateTime? now}) {
    if (report.processed.isEmpty && report.failed.isEmpty) return null;
    final mode = report.mode == CleanMode.clean ? 'clean' : 'simulate';
    final ts = (now ?? DateTime.now()).millisecondsSinceEpoch;
    _db.execute('BEGIN');
    try {
      _db.execute(
        'INSERT INTO sessions (started_at, mode, files_count, bytes_freed) VALUES (?, ?, ?, ?)',
        [ts, mode, report.processed.length, report.bytes],
      );
      final id = _db.lastInsertRowId;
      final stmt = _db.prepare(
          'INSERT INTO session_items (session_id, path, size, category, deleted) VALUES (?, ?, ?, ?, ?)');
      try {
        for (final i in report.processed) {
          stmt.execute([id, i.path, i.size, i.category.name, mode == 'clean' ? 1 : 0]);
        }
        for (final i in report.failed) {
          stmt.execute([id, i.path, i.size, i.category.name, 0]);
        }
      } finally {
        stmt.close();
      }
      _db.execute('COMMIT');
      return id;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  List<SessionRecord> listSessions({int limit = 200}) => [
        for (final r in _db.select(
            'SELECT * FROM sessions ORDER BY started_at DESC, id DESC LIMIT ?', [limit]))
          SessionRecord(
            id: r['id'] as int,
            startedAt: r['started_at'] as int,
            mode: r['mode'] as String,
            filesCount: r['files_count'] as int,
            bytesFreed: r['bytes_freed'] as int,
          ),
      ];

  List<SessionItemRecord> sessionItems(int sessionId) => [
        for (final r in _db.select(
            'SELECT * FROM session_items WHERE session_id = ? ORDER BY size DESC',
            [sessionId]))
          SessionItemRecord(
            path: r['path'] as String,
            size: r['size'] as int,
            category: r['category'] as String,
            deleted: (r['deleted'] as int) == 1,
          ),
      ];

  void clearHistory() {
    _db.execute('DELETE FROM session_items');
    _db.execute('DELETE FROM sessions');
  }

  // --- Exclusions ----------------------------------------------------------

  List<String> exclusions() => [
        for (final r in _db.select('SELECT path FROM exclusions ORDER BY path'))
          r['path'] as String,
      ];

  void addExclusion(String path) =>
      _db.execute('INSERT OR IGNORE INTO exclusions (path) VALUES (?)', [path]);

  void removeExclusion(String path) =>
      _db.execute('DELETE FROM exclusions WHERE path = ?', [path]);

  // --- Settings ------------------------------------------------------------

  String? getSetting(String key) {
    final rows = _db.select('SELECT value FROM settings WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  void setSetting(String key, String value) => _db.execute(
        'INSERT INTO settings (key, value) VALUES (?, ?) '
        'ON CONFLICT(key) DO UPDATE SET value = excluded.value',
        [key, value],
      );

  Map<String, String> allSettings() => {
        for (final r in _db.select('SELECT key, value FROM settings'))
          r['key'] as String: r['value'] as String,
      };
}
