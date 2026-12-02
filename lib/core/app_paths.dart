import 'dart:io';

/// Folder for the database and logs: `%LOCALAPPDATA%\SapuBersih`.
String appDataDir({Map<String, String>? env}) {
  final e = env ?? Platform.environment;
  final base = e['LOCALAPPDATA'] ?? e['APPDATA'] ?? Directory.systemTemp.path;
  return '$base\\SapuBersih';
}

String databasePath({Map<String, String>? env}) =>
    '${appDataDir(env: env)}\\sapubersih.db';

String logDir({Map<String, String>? env}) => '${appDataDir(env: env)}\\logs';
