import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/storage/model_parts.dart';

import '../../../../helpers/llm/model_folder.dart';

void main() {
  late ModelFolder folder;
  late ModelParts parts;

  setUp(() async {
    folder = await ModelFolder.create();
    final path = await folder.store.pathFor('a.gguf');
    parts = ModelParts(path, totalBytes: 10, partBytes: 4);
  });

  tearDown(() => folder.delete());

  test('splits a file into parts, the last one shorter', () {
    expect(parts.count, 3);
    expect([parts.start(2), parts.end(2)], [8, 10]);
    expect(parts.missing(), [0, 1, 2]);
    expect(parts.receivedBytes, 0);
  });

  test('a part that was cut off is still missing', () async {
    await folder.writePart('a.gguf', 0, [1, 2, 3]);

    expect(parts.missing(), [0, 1, 2]);
  });

  test('joins the parts in order and cleans up', () async {
    await folder.writePart('a.gguf', 2, [9, 10]);
    await folder.writePart('a.gguf', 0, [1, 2, 3, 4]);
    expect(parts.missing(), [1]);
    expect(parts.receivedBytes, 6);

    await folder.writePart('a.gguf', 1, [5, 6, 7, 8]);
    expect(parts.isComplete, isTrue);
    await parts.join();

    expect(await parts.joined.readAsBytes(), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(await parts.folder.exists(), isFalse);
  });

  test('goes on where joining was interrupted', () async {
    await folder.writeModel('a.gguf.part', [1, 2, 3, 4, 5, 6]);
    await folder.writePart('a.gguf', 1, [5, 6, 7, 8]);
    await folder.writePart('a.gguf', 2, [9, 10]);

    expect(parts.isComplete, isTrue);
    await parts.join();

    expect(await parts.joined.readAsBytes(), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
  });

  test('keeps the whole parts of a download of the old version', () async {
    await folder.writeModel('a.gguf.part', [1, 2, 3, 4, 5]);
    expect(parts.missing(), [1, 2]);

    await folder.writePart('a.gguf', 1, [5, 6, 7, 8]);
    await folder.writePart('a.gguf', 2, [9, 10]);
    await parts.join();

    expect(await parts.joined.readAsBytes(), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
  });

  test(
    'deletes the parts and the joined file, also when asked twice',
    () async {
      await folder.writeModel('a.gguf.part', [1]);
      await folder.writePart('a.gguf', 1, [5]);

      await Future.wait([parts.delete(), parts.delete()]);

      expect(await folder.models.list().toList(), isEmpty);
    },
  );
}
