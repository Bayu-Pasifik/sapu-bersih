import 'dart:convert';
import 'dart:io';

import 'version.dart';

sealed class UpdateResult {
  const UpdateResult();
}

/// This build is the newest one (or no release exists yet).
class UpToDate extends UpdateResult {
  const UpToDate(this.current);
  final String current;
}

class UpdateAvailable extends UpdateResult {
  const UpdateAvailable({
    required this.version,
    required this.pageUrl,
    required this.notes,
    this.installerUrl,
    this.checksumsUrl,
  });

  final String version;

  /// Release page to open in the browser.
  final String pageUrl;
  final String notes;

  /// Direct link to the installer asset, when the release has one.
  final String? installerUrl;

  /// Direct link to `SHA256SUMS.txt`, used to check the download.
  final String? checksumsUrl;
}

class UpdateFailed extends UpdateResult {
  const UpdateFailed(this.message);
  final String message;
}

/// Fetches the body of [uri]. Throws on network errors; returns the status
/// code with it so the checker can tell "no releases yet" from a real failure.
typedef Fetcher = Future<({int status, String body})> Function(Uri uri);

Future<({int status, String body})> _httpFetch(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await client.getUrl(uri);
    // A generic agent: no name, machine or version details leave the PC.
    req.headers.set(HttpHeaders.userAgentHeader, 'SapuBersih-update-check');
    req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    final res = await req.close().timeout(const Duration(seconds: 15));
    final body = await res.transform(utf8.decoder).join();
    return (status: res.statusCode, body: body);
  } finally {
    client.close(force: true);
  }
}

/// Asks GitHub for the latest release and compares it with [current].
///
/// Read-only: downloading is up to [UpdateInstaller], on request. Drafts and
/// pre-releases are ignored by the `/releases/latest` endpoint.
class UpdateChecker {
  const UpdateChecker({
    this.fetch = _httpFetch,
    this.current = appVersion,
    this.api = releasesApi,
  });

  final Fetcher fetch;
  final String current;
  final String api;

  Future<UpdateResult> check() async {
    final cur = SemVer.tryParse(current);
    if (cur == null) return const UpdateFailed('invalid current version');

    ({int status, String body}) res;
    try {
      res = await fetch(Uri.parse(api));
    } on Exception catch (e) {
      return UpdateFailed('$e');
    }

    // No release published yet: nothing newer can exist.
    if (res.status == 404) return UpToDate(current);
    if (res.status != 200) return UpdateFailed('HTTP ${res.status}');

    final Object? json;
    try {
      json = jsonDecode(res.body);
    } on FormatException {
      return const UpdateFailed('invalid response');
    }
    if (json is! Map<String, dynamic>) return const UpdateFailed('invalid response');

    final tag = json['tag_name'];
    final latest = tag is String ? SemVer.tryParse(tag) : null;
    if (latest == null) return const UpdateFailed('invalid release tag');
    if (!(latest > cur)) return UpToDate(current);

    String? installer;
    String? checksums;
    final assets = json['assets'];
    if (assets is List) {
      for (final a in assets) {
        if (a is Map<String, dynamic>) {
          final name = a['name'];
          final url = a['browser_download_url'];
          if (name is! String || url is! String) continue;
          if (name.contains('Setup') && name.endsWith('.exe')) installer ??= url;
          if (name == 'SHA256SUMS.txt') checksums = url;
        }
      }
    }
    final page = json['html_url'];
    return UpdateAvailable(
      version: latest.toString(),
      pageUrl: page is String && page.startsWith('https://github.com/') ? page : releasesPage,
      notes: (json['body'] as String?)?.trim() ?? '',
      installerUrl: installer,
      checksumsUrl: checksums,
    );
  }
}
