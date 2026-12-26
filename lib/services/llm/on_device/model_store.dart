import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'model_catalog.dart';

class StoredModel {
  const StoredModel({
    required this.fileName,
    required this.path,
    required this.sizeBytes,
    this.curated,
  });

  final String fileName;
  final String path;
  final int sizeBytes;

  final CuratedModel? curated;

  bool get isImported => curated == null;

  String get displayName => curated?.name ?? fileName;

  int get ramBytes => curated?.ramBytes ?? estimateRamBytes(sizeBytes);
}

class ModelStore {
  ModelStore({Future<Directory> Function()? directory})
    : _directory = directory ?? _defaultDirectory;

  static const String partSuffix = '.part';

  final Future<Directory> Function() _directory;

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
      models.add(
        StoredModel(
          fileName: name,
          path: entity.path,
          sizeBytes: await entity.length(),
          curated: curatedModelForFile(name),
        ),
      );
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
    await for (final entity in dir.list()) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  Future<int> partialBytes(String fileName) async {
    final part = File('${await pathFor(fileName)}$partSuffix');
    if (!await part.exists()) return 0;
    return part.length();
  }

  Future<void> delete(String fileName) async {
    final path = await pathFor(fileName);
    for (final file in [File(path), File('$path$partSuffix')]) {
      if (await file.exists()) await file.delete();
    }
  }

  Future<StoredModel> import(
    String sourcePath, {
    bool deleteSource = false,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw SummarizationException(L10n.current.modelFileGone);
    }
    if (!await isGguf(source)) {
      throw SummarizationException(
        L10n.current.modelNotGguf(p.basename(sourcePath)),
      );
    }

    final dir = await directory();
    var base = p.basename(sourcePath);
    if (!base.toLowerCase().endsWith('.gguf')) base = '$base.gguf';
    var target = File(p.join(dir.path, base));
    var copy = 1;
    while (await target.exists()) {
      final stem = p.basenameWithoutExtension(base);
      target = File(p.join(dir.path, '$stem-$copy.gguf'));
      copy++;
    }

    final temporary = File('${target.path}$partSuffix');
    try {
      await source.copy(temporary.path);
      await temporary.rename(target.path);
    } on FileSystemException catch (e) {
      if (await temporary.exists()) await temporary.delete();
      throw SummarizationException(
        L10n.current.modelCopyFailed(e.osError?.message ?? e.message),
      );
    }
    if (deleteSource) {
      try {
        await source.delete();
      } on FileSystemException catch (_) {}
    }

    final name = p.basename(target.path);
    return StoredModel(
      fileName: name,
      path: target.path,
      sizeBytes: await target.length(),
      curated: curatedModelForFile(name),
    );
  }

  static Future<bool> isGguf(File file) async {
    try {
      final bytes = await file
          .openRead(0, 4)
          .fold<List<int>>(
            <int>[],
            (previous, element) => previous..addAll(element),
          );
      return bytes.length == 4 &&
          bytes[0] == 0x47 &&
          bytes[1] == 0x47 &&
          bytes[2] == 0x55 &&
          bytes[3] == 0x46;
    } on FileSystemException {
      return false;
    }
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
