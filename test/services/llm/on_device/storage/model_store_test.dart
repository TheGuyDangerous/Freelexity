import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';

import '../../../../helpers/llm/model_folder.dart';

void main() {
  late ModelFolder folder;

  setUp(() async => folder = await ModelFolder.create());

  tearDown(() => folder.delete());

  test('creates the model folder on first use', () async {
    expect(await folder.models.exists(), isFalse);

    await folder.store.directory();

    expect(await folder.models.exists(), isTrue);
  });

  test(
    'lists complete GGUF files, curated first, with their catalog entry',
    () async {
      await folder.store.directory();
      final curated = curatedModels[1];
      await folder.writeModel('zz-custom.gguf', ggufBytes);
      await folder.writeModel(curated.fileName, ggufBytes);
      await folder.writeModel('half.gguf.part', [1, 2, 3]);
      await folder.writeModel('notes.txt', [1]);

      final models = await folder.store.list();

      expect(models.map((m) => m.fileName), [
        curated.fileName,
        'zz-custom.gguf',
      ]);
      expect(models.first.curated, same(curated));
      expect(models.first.displayName, curated.name);
      expect(models.last.isImported, isTrue);
      expect(models.last.sizeBytes, ggufBytes.length);
      expect(models.last.ramBytes, estimateRamBytes(ggufBytes.length));
    },
  );

  test(
    'counts every file, unfinished downloads included, as used space',
    () async {
      await folder.store.directory();
      await folder.writeModel('a.gguf', List.filled(100, 0));
      await folder.writeModel('b.gguf.part', List.filled(50, 0));

      expect(await folder.store.usedBytes(), 150);
      expect(await folder.store.partialBytes('b.gguf'), 50);
      expect(await folder.store.partialBytes('a.gguf'), 0);
    },
  );

  test('delete removes a model and its unfinished download', () async {
    await folder.store.directory();
    await folder.writeModel('a.gguf', ggufBytes);
    await folder.writeModel('a.gguf.part', ggufBytes);

    await folder.store.delete('a.gguf');

    expect(await folder.models.list().toList(), isEmpty);
  });

  test('refuses names that would leave the model folder', () async {
    expect(() => folder.store.delete('../secrets.gguf'), throwsArgumentError);
    expect(() => folder.store.pathFor('/etc/passwd'), throwsArgumentError);
  });
}
