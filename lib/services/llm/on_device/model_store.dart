import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'model_catalog.dart';

/// A GGUF file in the app's model library.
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

  /// The catalog entry this file was downloaded from; null when imported.
  final CuratedModel? curated;

  bool get isImported => curated == null;

  String get displayName => curated?.name ?? fileName;

  int get ramBytes => curated?.ramBytes ?? estimateRamBytes(sizeBytes);
}

/// The folder of GGUF files the app owns: lists, imports and deletes them
/// and reports the space they take.
///
/// Files live in the app support directory, which the OS does not purge
/// like a cache. A download in progress is kept as `<name>.part`.
class ModelStore {
  ModelStore({Future<Directory> Function()? directory})
    : _directory = directory ?? _defaultDirectory;

  static const String partSuffix = '.part';

  final Future<Directory> Function() _directory;

  static Future<Directory> _defaultDirectory() async {
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'models'));
  }

  /// The model folder, created if missing.
  Future<Directory> directory() async {
    final dir = await _directory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Where [fileName] lives in the library, whether or not it exists yet.
  Future<String> pathFor(String fileName) async {
    _checkName(fileName);
    return p.join((await directory()).path, fileName);
  }

  /// Complete GGUF files in the library, curated ones first in catalog order.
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

  /// Bytes used by the library, unfinished downloads included.
  Future<int> usedBytes() async {
    final dir = await directory();
    var total = 0;
    await for (final entity in dir.list()) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  /// Bytes already downloaded for [fileName], 0 when no download is pending.
  Future<int> partialBytes(String fileName) async {
    final part = File('${await pathFor(fileName)}$partSuffix');
    if (!await part.exists()) return 0;
    return part.length();
  }

  /// Deletes [fileName] and any unfinished download of it.
  Future<void> delete(String fileName) async {
    final path = await pathFor(fileName);
    for (final file in [File(path), File('$path$partSuffix')]) {
      if (await file.exists()) await file.delete();
    }
  }

  /// Copies the GGUF file at [sourcePath] into the library and returns it.
  ///
  /// The file must start with the GGUF magic bytes. A name already in the
  /// library gets a numbered suffix. With [deleteSource], the source is
  /// removed afterwards, which suits the temporary copies file pickers make.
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

    // Copy under a temporary name so a half-copied file is never listed.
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
      } on FileSystemException {
        // The copy succeeded; a leftover temporary file is harmless.
      }
    }

    final name = p.basename(target.path);
    return StoredModel(
      fileName: name,
      path: target.path,
      sizeBytes: await target.length(),
      curated: curatedModelForFile(name),
    );
  }

  /// Whether [file] starts with the four GGUF magic bytes.
  static Future<bool> isGguf(File file) async {
    try {
      final bytes = await file
          .openRead(0, 4)
          .fold<List<int>>(
            <int>[],
            (previous, element) => previous..addAll(element),
          );
      return bytes.length == 4 &&
          bytes[0] == 0x47 && // G
          bytes[1] == 0x47 && // G
          bytes[2] == 0x55 && // U
          bytes[3] == 0x46; // F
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
