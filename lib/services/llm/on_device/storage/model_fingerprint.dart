import 'dart:io';

import 'package:path/path.dart' as p;

Future<String?> modelFingerprint(String path) async {
  try {
    final stat = await File(path).stat();
    if (stat.type == FileSystemEntityType.notFound) return null;
    return '${stat.size}-${stat.modified.millisecondsSinceEpoch}';
  } on FileSystemException {
    return null;
  }
}

String onDeviceModelId(String? path, String? fingerprint) {
  if (path == null || path.isEmpty) return 'device:none';
  final stamp = fingerprint == null ? '' : '@$fingerprint';
  return 'device:${p.basename(path)}$stamp';
}
