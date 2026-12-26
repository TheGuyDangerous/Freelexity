import 'dart:io';

import 'package:path/path.dart' as p;

import '../catalog/curated_model.dart';
import '../catalog/model_catalog.dart';

const String partSuffix = '.part';

class StoredModel {
  final String fileName;
  final String path;
  final int sizeBytes;
  final CuratedModel? curated;

  const StoredModel({
    required this.fileName,
    required this.path,
    required this.sizeBytes,
    this.curated,
  });

  static Future<StoredModel> fromFile(File file) async {
    final name = p.basename(file.path);
    return StoredModel(
      fileName: name,
      path: file.path,
      sizeBytes: await file.length(),
      curated: curatedModelForFile(name),
    );
  }

  bool get isImported => curated == null;

  String get displayName => curated?.name ?? fileName;

  int get ramBytes => curated?.ramBytes ?? estimateRamBytes(sizeBytes);
}
