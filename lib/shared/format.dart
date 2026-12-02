/// Formats a byte count as `3,4 GB` style text (decimal comma, Indonesian).
/// Decimal separator used by [formatBytes]; set from the chosen language.
String decimalSeparator = ',';

String formatBytes(int bytes, {String? separator}) {
  final sep = separator ?? decimalSeparator;
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var value = bytes / 1024;
  var i = 0;
  while (value >= 1024 && i < units.length - 1) {
    value /= 1024;
    i++;
  }
  final text = value >= 100
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1).replaceAll('.', sep);
  return '$text ${units[i]}';
}

String formatDate(int millis) {
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year}';
}

String formatDateTime(int millis) {
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}

/// Shortens a path in the middle: `D:\Coding\...\file.txt`.
String shortenPath(String path, {int max = 60}) {
  if (path.length <= max) return path;
  final keep = (max - 3) ~/ 2;
  return '${path.substring(0, keep)}...${path.substring(path.length - keep)}';
}
