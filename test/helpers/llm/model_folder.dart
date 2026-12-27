import 'dart:io';

import 'package:freelexity/services/llm/on_device/storage/model_parts.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:path/path.dart' as p;

const ggufBytes = [0x47, 0x47, 0x55, 0x46, 1, 2, 3, 4];

class ModelFolder {
  final Directory root;

  ModelFolder(this.root);

  static Future<ModelFolder> create() async =>
      ModelFolder(await Directory.systemTemp.createTemp('model_store_test'));

  Directory get models => Directory(p.join(root.path, 'models'));

  late final ModelStore store = ModelStore(directory: () async => models);

  Future<File> writeModel(String name, List<int> bytes) =>
      File(p.join(models.path, name)).writeAsBytes(bytes);

  Future<File> writePart(String name, int index, List<int> bytes) async {
    final file = File(p.join(models.path, '$name$partsSuffix', '$index'));
    await file.create(recursive: true);
    return file.writeAsBytes(bytes);
  }

  Future<String> writeSource(String name, List<int> bytes) async {
    final file = File(p.join(root.path, name));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<void> delete() => root.delete(recursive: true);
}
