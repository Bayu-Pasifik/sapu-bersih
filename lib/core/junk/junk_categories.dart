import 'dart:io';

/// What a junk category cleans. Plain data so it can be sent to an isolate.
class JunkSpec {
  const JunkSpec({
    required this.id,
    required this.name,
    required this.description,
    required this.roots,
    this.namePattern,
    this.minAgeHours = 0,
    this.needsAdmin = false,
    this.permanent = true,
    this.special,
  });

  final String id;
  final String name;
  final String description;

  /// Folders whose direct children are candidates. The folders themselves
  /// are never removed.
  final List<String> roots;

  /// Only children whose name matches this regex (case-insensitive).
  final String? namePattern;

  /// Skip anything modified more recently than this (it may be in use).
  final int minAgeHours;
  final bool needsAdmin;

  /// True for disposable caches: deleted without the Recycle Bin.
  final bool permanent;

  /// `recycleBin` for the Recycle Bin itself, which has its own API.
  final String? special;
}

/// All junk categories, resolved against [env] (defaults to the process
/// environment). Missing folders are simply skipped at scan time.
List<JunkSpec> defaultJunkSpecs({Map<String, String>? env}) {
  final e = env ?? Platform.environment;
  final temp = e['TEMP'] ?? e['TMP'];
  final local = e['LOCALAPPDATA'];
  final windir = e['SystemRoot'] ?? e['WINDIR'] ?? r'C:\Windows';

  String? at(String? base, String rest) => base == null ? null : '$base\\$rest';
  List<String> some(Iterable<String?> xs) => xs.whereType<String>().toList();

  return [
    JunkSpec(
      id: 'user_temp',
      name: 'File sementara pengguna',
      description: 'Folder Temp milik akun Anda. File yang baru diubah dilewati.',
      roots: some([temp]),
      minAgeHours: 24,
    ),
    JunkSpec(
      id: 'chrome_cache',
      name: 'Cache Google Chrome',
      description: 'Cache halaman web. Chrome membuatnya lagi saat dibutuhkan.',
      roots: some([
        at(local, r'Google\Chrome\User Data\Default\Cache'),
        at(local, r'Google\Chrome\User Data\Default\Code Cache'),
        at(local, r'Google\Chrome\User Data\Default\GPUCache'),
      ]),
    ),
    JunkSpec(
      id: 'edge_cache',
      name: 'Cache Microsoft Edge',
      description: 'Cache halaman web Edge. Dibuat ulang otomatis.',
      roots: some([
        at(local, r'Microsoft\Edge\User Data\Default\Cache'),
        at(local, r'Microsoft\Edge\User Data\Default\Code Cache'),
        at(local, r'Microsoft\Edge\User Data\Default\GPUCache'),
      ]),
    ),
    JunkSpec(
      id: 'thumbnails',
      name: 'Cache thumbnail',
      description: 'Gambar mini Explorer. Dibuat ulang saat folder dibuka.',
      roots: some([at(local, r'Microsoft\Windows\Explorer')]),
      namePattern: r'^(thumbcache|iconcache)_.*\.db$',
    ),
    JunkSpec(
      id: 'crash_dumps',
      name: 'Laporan crash lama',
      description: 'File .dmp dari aplikasi yang pernah crash.',
      roots: some([at(local, 'CrashDumps')]),
      namePattern: r'\.dmp$',
      minAgeHours: 24 * 7,
    ),
    JunkSpec(
      id: 'windows_temp',
      name: 'Temp Windows',
      description: 'Folder Temp sistem. Perlu hak administrator.',
      roots: ['$windir\\Temp'],
      minAgeHours: 24,
      needsAdmin: true,
    ),
    JunkSpec(
      id: 'windows_update',
      name: 'Cache Windows Update',
      description: 'Paket pembaruan yang sudah terpasang. Perlu hak administrator.',
      roots: ['$windir\\SoftwareDistribution\\Download'],
      needsAdmin: true,
    ),
    const JunkSpec(
      id: 'recycle_bin',
      name: 'Recycle Bin',
      description: 'File yang sudah Anda hapus sebelumnya. Mengosongkan ini permanen.',
      roots: [],
      permanent: true,
      special: 'recycleBin',
    ),
  ];
}
