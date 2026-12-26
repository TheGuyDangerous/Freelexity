import 'dart:io';

Future<String?> modelFingerprint(String path) async {
  try {
    final stat = await File(path).stat();
    if (stat.type == FileSystemEntityType.notFound) return null;
    return '${stat.size}-${stat.modified.millisecondsSinceEpoch}';
  } on FileSystemException {
    return null;
  }
}
