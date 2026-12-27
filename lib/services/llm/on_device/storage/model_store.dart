import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../catalog/curated_model.dart';
import '../catalog/model_catalog.dart';
import 'gguf_import.dart';
import 'model_parts.dart';
import 'stored_model.dart';

class ModelStore {
  final Future<Directory> Function() _directory;

  ModelStore({this._directory = _defaultDirectory});

  static Future<Directory> _defaultDirectory() async {
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'models'));
  }

  Future<Directory> directory() async {
    final dir = await _directory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<String> pathFor(String fileName) async {
    _checkName(fileName);
    return p.join((await directory()).path, fileName);
  }

  Future<List<StoredModel>> list() async {
    final dir = await directory();
    final models = <StoredModel>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!name.toLowerCase().endsWith('.gguf')) continue;
      models.add(await StoredModel.fromFile(entity));
    }
    int rank(StoredModel m) {
      final index = curatedModels.indexWhere((c) => c.fileName == m.fileName);
      return index < 0 ? curatedModels.length : index;
    }

    models.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : a.fileName.compareTo(b.fileName);
    });
    return models;
  }

  Future<int> usedBytes() async {
    final dir = await directory();
    var total = 0;
    final entities = dir
        .list(recursive: true)
        .handleError((_) {}, test: (e) => e is PathNotFoundException);
    await for (final entity in entities) {
      final stat = await entity.stat();
      if (stat.type == FileSystemEntityType.file) total += stat.size;
    }
    return total;
  }

  Future<ModelParts> partsOf(CuratedModel model) async =>
      ModelParts(await pathFor(model.fileName), totalBytes: model.sizeBytes);

  Future<void> delete(String fileName) async {
    final file = File(await pathFor(fileName));
    if (await file.exists()) await file.delete();
    await ModelParts(file.path, totalBytes: 0).delete();
  }

  Future<StoredModel> import(
    String sourcePath, {
    bool deleteSource = false,
  }) async {
    final source = File(sourcePath);
    final model = await importGguf(source, await directory());
    if (deleteSource) {
      try {
        await source.delete();
      } on FileSystemException catch (_) {}
    }
    return model;
  }

  static void _checkName(String fileName) {
    if (fileName.isEmpty ||
        fileName != p.basename(fileName) ||
        fileName == '.' ||
        fileName == '..') {
      throw ArgumentError.value(fileName, 'fileName', 'Not a plain file name');
    }
  }
}
