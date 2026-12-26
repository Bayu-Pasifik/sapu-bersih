import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'version.dart';

/// Opens [uri] as a byte stream. Throws unless the server answers 200.
typedef Downloader = Future<({int length, Stream<List<int>> body})> Function(Uri uri);

Future<({int length, Stream<List<int>> body})> _httpDownload(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  final req = await client.getUrl(uri);
  req.headers.set(HttpHeaders.userAgentHeader, 'SapuBersih-update');
  final res = await req.close().timeout(const Duration(seconds: 30));
  if (res.statusCode != 200) {
    client.close(force: true);
    throw HttpException('HTTP ${res.statusCode}', uri: uri);
  }
  return (length: res.contentLength, body: res.timeout(const Duration(seconds: 30)));
}

/// Downloads a release installer, checks it and runs it over this install.
class UpdateInstaller {
  const UpdateInstaller({this.download = _httpDownload, this.appDir, this.tempDir});

  final Downloader download;

  /// Folder of the running program. Defaults to the executable's folder.
  final String? appDir;
  final String? tempDir;

  /// Only a copy made by the installer can be replaced by it. A portable or
  /// development copy would end up as a second app.
  bool get canInstall =>
      Platform.isWindows &&
      File(p.join(appDir ?? p.dirname(Platform.resolvedExecutable), 'unins000.exe'))
          .existsSync();

  /// Saves the installer and returns it once its SHA-256 matches the list
  /// published with the release. [onProgress] gets 0..1.
  Future<File> fetch({
    required String installerUrl,
    required String checksumsUrl,
    void Function(double progress)? onProgress,
  }) async {
    final installer = _releaseAsset(installerUrl);
    final sums = _releaseAsset(checksumsUrl);
    final name = installer.pathSegments.last;
    if (!RegExp(r'^SapuBersih-Setup-[0-9A-Za-z.\-]+\.exe$').hasMatch(name)) {
      throw const FormatException('unexpected installer name');
    }

    final list = await utf8.decodeStream((await download(sums)).body);
    String? expected;
    for (final line in const LineSplitter().convert(list)) {
      final parts = line.trim().split(RegExp(r'\s+'));
      if (parts.length == 2 && parts[1] == name) expected = parts[0].toLowerCase();
    }
    if (expected == null) throw const FormatException('checksum not listed');

    final dir = await Directory(tempDir ?? Directory.systemTemp.path)
        .createTemp('sapubersih-update-');
    final file = File(p.join(dir.path, name));
    final res = await download(installer);
    final sink = file.openWrite();
    try {
      var got = 0;
      await sink.addStream(res.body.map((chunk) {
        got += chunk.length;
        if (res.length > 0) onProgress?.call(got / res.length);
        return chunk;
      }));
    } finally {
      await sink.close();
    }

    final actual = (await sha256.bind(file.openRead()).first).toString();
    if (actual != expected) {
      await file.delete();
      throw const FormatException('checksum mismatch');
    }
    return file;
  }

  /// Starts the installer on its own. It replaces this copy and reopens it,
  /// so the caller should quit right after.
  Future<void> run(File installer) async {
    await Process.start(
      installer.path,
      const ['/SILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/CLOSEAPPLICATIONS', '/RELAUNCH'],
      mode: ProcessStartMode.detached,
    );
  }

  /// Refuses anything that is not a file from this project's releases.
  static Uri _releaseAsset(String url) {
    final uri = Uri.parse(url);
    if (uri.scheme != 'https' ||
        uri.host != 'github.com' ||
        !uri.path.startsWith('${Uri.parse(releasesPage).path}/download/')) {
      throw const FormatException('unexpected download address');
    }
    return uri;
  }
}
