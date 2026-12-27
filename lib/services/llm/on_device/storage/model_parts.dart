import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../catalog/curated_model.dart';
import 'stored_model.dart';

const String partsSuffix = '.parts';

class ModelParts {
  final String modelPath;
  final int totalBytes;
  final int partBytes;

  ModelParts(this.modelPath, {required this.totalBytes, int? partBytes})
    : partBytes = partBytes ?? (Platform.isIOS ? 8 : 16) * megabyte;

  Directory get folder => Directory('$modelPath$partsSuffix');

  File get joined => File('$modelPath$partSuffix');

  int get count => (totalBytes / partBytes).ceil();

  File file(int index) => File(p.join(folder.path, '$index'));

  int start(int index) => index * partBytes;

  int end(int index) => min(start(index) + partBytes, totalBytes);

  int bytesOf(int index) => end(index) - start(index);

  List<int> missing() {
    final joinedBytes = joined.statSync().size;
    return [
      for (var i = 0; i < count; i++)
        if (joinedBytes < end(i) && file(i).statSync().size != bytesOf(i)) i,
    ];
  }

  int get receivedBytes =>
      missing().fold(totalBytes, (sum, i) => sum - bytesOf(i));

  bool get isComplete => missing().isEmpty;

  Future<void> join() async {
    final target = await joined.open(mode: FileMode.append);
    try {
      for (var i = 0; i < count; i++) {
        final part = file(i);
        if (!await part.exists()) continue;
        await target.setPosition(start(i));
        await for (final bytes in part.openRead()) {
          await target.writeFrom(bytes);
        }
        await target.flush();
        await part.delete();
      }
    } finally {
      await target.close();
    }
    if (await folder.exists()) await folder.delete(recursive: true);
  }

  Future<void> delete() async {
    for (final entity in [joined, folder]) {
      try {
        await entity.delete(recursive: true);
      } on PathNotFoundException catch (_) {}
    }
  }
}
