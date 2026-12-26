import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../../l10n/l10n.dart';
import '../../summarization_provider.dart';
import 'stored_model.dart';

Future<StoredModel> importGguf(File source, Directory folder) async {
  final sourceName = p.basename(source.path);
  if (!await source.exists()) {
    throw SummarizationException(L10n.current.modelFileGone);
  }
  if (!await isGguf(source)) {
    throw SummarizationException(L10n.current.modelNotGguf(sourceName));
  }

  final target = await _freeFile(folder, sourceName);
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
  return StoredModel.fromFile(target);
}

Future<File> _freeFile(Directory folder, String name) async {
  if (!name.toLowerCase().endsWith('.gguf')) name = '$name.gguf';
  final stem = p.basenameWithoutExtension(name);
  var file = File(p.join(folder.path, name));
  for (var copy = 1; await file.exists(); copy++) {
    file = File(p.join(folder.path, '$stem-$copy.gguf'));
  }
  return file;
}

Future<bool> isGguf(File file) async {
  try {
    final bytes = await file.openRead(0, 4).expand((part) => part).toList();
    return String.fromCharCodes(bytes) == 'GGUF';
  } on FileSystemException {
    return false;
  }
}
