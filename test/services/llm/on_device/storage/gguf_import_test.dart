import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/storage/gguf_import.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:path/path.dart' as p;

import '../../../../helpers/app/failures.dart';
import '../../../../helpers/l10n/l10n.dart';
import '../../../../helpers/llm/model_folder.dart';

const _png = [0x89, 0x50, 0x4e, 0x47, 0];

void main() {
  late ModelFolder folder;

  setUp(() async => folder = await ModelFolder.create());

  tearDown(() => folder.delete());

  test('copies a GGUF file into the library', () async {
    final path = await folder.writeSource('custom.gguf', ggufBytes);

    final model = await folder.store.import(path);

    expect(model.fileName, 'custom.gguf');
    expect(model.path, p.join(folder.models.path, 'custom.gguf'));
    expect(await File(model.path).readAsBytes(), ggufBytes);
    expect(await File(path).exists(), isTrue, reason: 'source kept');
    expect(await File('${model.path}.part').exists(), isFalse);
  });

  test('can delete a temporary source after copying', () async {
    final path = await folder.writeSource('picked.gguf', ggufBytes);

    await folder.store.import(path, deleteSource: true);

    expect(await File(path).exists(), isFalse);
  });

  test('adds the .gguf extension and avoids overwriting', () async {
    final first = await folder.store.import(
      await folder.writeSource('model.bin', ggufBytes),
    );
    final second = await folder.store.import(
      await folder.writeSource('model.bin', ggufBytes),
    );
    final third = await folder.store.import(
      await folder.writeSource('model.bin', ggufBytes),
    );

    expect(first.fileName, 'model.bin.gguf');
    expect(second.fileName, 'model.bin-1.gguf');
    expect(third.fileName, 'model.bin-2.gguf');
  });

  test('rejects files that are not GGUF', () async {
    final path = await folder.writeSource('photo.gguf', _png);

    await expectLater(
      folder.store.import(path),
      failsWith('photo.gguf is not a GGUF model file.'),
    );
    expect(await folder.store.list(), isEmpty);
  });

  test('explains a source that has gone', () async {
    await expectLater(
      folder.store.import(p.join(folder.root.path, 'missing.gguf')),
      throwsA(isA<SummarizationException>()),
    );
  });

  test('isGguf checks the magic bytes', () async {
    final good = File(p.join(folder.root.path, 'g'))
      ..writeAsBytesSync(ggufBytes);
    final short = File(p.join(folder.root.path, 's'))
      ..writeAsBytesSync([0x47, 0x47]);

    expect(await isGguf(good), isTrue);
    expect(await isGguf(short), isFalse);
    expect(await isGguf(File(p.join(folder.root.path, 'none'))), isFalse);
  });

  test('rejects a file that is not GGUF in the app language', () async {
    useLocale('es');
    final path = await folder.writeSource('photo.gguf', _png);

    await expectLater(
      folder.store.import(path),
      failsWith('photo.gguf no es un archivo de modelo GGUF.'),
    );
  });
}
