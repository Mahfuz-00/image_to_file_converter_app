import 'dart:io';
import 'package:path/path.dart' as p;

Future<bool> fileExists(String path) async {
  try {
    return await File(path).exists();
  } catch (_) {
    return false;
  }
}

Future<int> getFileSizeBytes(String path) async {
  try {
    if (!await fileExists(path)) return 0;
    return await File(path).length();
  } catch (_) {
    return 0;
  }
}

String getFileNameFromPath(String path) {
  return p.basename(path);
}

String getFileExtension(String path) {
  return p.extension(path).toLowerCase();
}

String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const suffixes = ['B', 'KB', 'MB', 'GB'];
  var i = 0;
  double size = bytes.toDouble();
  while (size >= 1024 && i < suffixes.length - 1) {
    size /= 1024;
    i++;
  }
  return '${size.toStringAsFixed(1)} ${suffixes[i]}';
}

String formatDateTime(DateTime dt) {
  return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}