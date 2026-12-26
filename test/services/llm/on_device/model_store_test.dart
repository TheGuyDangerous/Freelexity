import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/gguf_import.dart';
import 'package:freelexity/services/llm/on_device/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/model_store.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/l10n.dart';

const _gguf = [0x47, 0x47, 0x55, 0x46, 1, 2, 3, 4];

void main() {
  late Directory root;
  late Directory modelsDir;
  late ModelStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('model_store_test');
    modelsDir = Directory(p.join(root.path, 'models'));
    store = ModelStore(directory: () async => modelsDir);
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  Future<File> writeModel(String name, List<int> bytes) =>
      File(p.join(modelsDir.path, name)).writeAsBytes(bytes);

  test('creates the model folder on first use', () async {
    expect(await modelsDir.exists(), isFalse);

    await store.directory();

    expect(await modelsDir.exists(), isTrue);
  });

  test(
    'lists complete GGUF files, curated first, with their catalog entry',
    () async {
      await store.directory();
      final curated = curatedModels[1];
      await writeModel('zz-custom.gguf', _gguf);
      await writeModel(curated.fileName, _gguf);
      await writeModel('half.gguf.part', [1, 2, 3]);
      await writeModel('notes.txt', [1]);

      final models = await store.list();

      expect(models.map((m) => m.fileName), [
        curated.fileName,
        'zz-custom.gguf',
      ]);
      expect(models.first.curated, same(curated));
      expect(models.first.displayName, curated.name);
      expect(models.last.isImported, isTrue);
      expect(models.last.sizeBytes, _gguf.length);
      expect(models.last.ramBytes, estimateRamBytes(_gguf.length));
    },
  );

  test(
    'counts every file, unfinished downloads included, as used space',
    () async {
      await store.directory();
      await writeModel('a.gguf', List.filled(100, 0));
      await writeModel('b.gguf.part', List.filled(50, 0));

      expect(await store.usedBytes(), 150);
      expect(await store.partialBytes('b.gguf'), 50);
      expect(await store.partialBytes('a.gguf'), 0);
    },
  );

  test('delete removes a model and its unfinished download', () async {
    await store.directory();
    await writeModel('a.gguf', _gguf);
    await writeModel('a.gguf.part', _gguf);

    await store.delete('a.gguf');

    expect(await modelsDir.list().toList(), isEmpty);
  });

  test('refuses names that would leave the model folder', () async {
    expect(() => store.delete('../secrets.gguf'), throwsArgumentError);
    expect(() => store.pathFor('/etc/passwd'), throwsArgumentError);
  });

  group('import', () {
    Future<String> source(String name, List<int> bytes) async {
      final file = File(p.join(root.path, name));
      await file.writeAsBytes(bytes);
      return file.path;
    }

    test('copies a GGUF file into the library', () async {
      final path = await source('custom.gguf', _gguf);

      final model = await store.import(path);

      expect(model.fileName, 'custom.gguf');
      expect(model.path, p.join(modelsDir.path, 'custom.gguf'));
      expect(await File(model.path).readAsBytes(), _gguf);
      expect(await File(path).exists(), isTrue, reason: 'source kept');
      expect(await File('${model.path}.part').exists(), isFalse);
    });

    test('can delete a temporary source after copying', () async {
      final path = await source('picked.gguf', _gguf);

      await store.import(path, deleteSource: true);

      expect(await File(path).exists(), isFalse);
    });

    test('adds the .gguf extension and avoids overwriting', () async {
      final first = await store.import(await source('model.bin', _gguf));
      final second = await store.import(await source('model.bin', _gguf));
      final third = await store.import(await source('model.bin', _gguf));

      expect(first.fileName, 'model.bin.gguf');
      expect(second.fileName, 'model.bin-1.gguf');
      expect(third.fileName, 'model.bin-2.gguf');
    });

    test('rejects files that are not GGUF', () async {
      final path = await source('photo.gguf', [0x89, 0x50, 0x4e, 0x47, 0]);

      await expectLater(
        store.import(path),
        throwsA(
          isA<SummarizationException>().having(
            (e) => e.message,
            'message',
            'photo.gguf is not a GGUF model file.',
          ),
        ),
      );
      expect(await store.list(), isEmpty);
    });

    test('explains a source that has gone', () async {
      await expectLater(
        store.import(p.join(root.path, 'missing.gguf')),
        throwsA(isA<SummarizationException>()),
      );
    });
  });

  test('isGguf checks the magic bytes', () async {
    final good = File(p.join(root.path, 'g'))..writeAsBytesSync(_gguf);
    final short = File(p.join(root.path, 's'))..writeAsBytesSync([0x47, 0x47]);

    expect(await isGguf(good), isTrue);
    expect(await isGguf(short), isFalse);
    expect(await isGguf(File(p.join(root.path, 'none'))), isFalse);
  });

  test('rejects a file that is not GGUF in the app language', () async {
    useLocale('es');
    final dir = Directory.systemTemp.createTempSync('model_store_l10n');
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = ModelStore(
      directory: () async => Directory(p.join(dir.path, 'models')),
    );
    final path = p.join(dir.path, 'photo.gguf');
    File(path).writeAsBytesSync([0x89, 0x50, 0x4e, 0x47, 0]);

    await expectLater(
      store.import(path),
      throwsA(
        isA<SummarizationException>().having(
          (e) => e.message,
          'message',
          'photo.gguf no es un archivo de modelo GGUF.',
        ),
      ),
    );
  });
}
