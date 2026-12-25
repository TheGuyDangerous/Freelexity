import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/model_catalog.dart';

void main() {
  test('offers the models the issue asks for', () {
    final names = curatedModels.map((m) => m.name).join(', ');

    expect(names, contains('Llama 3.2 1B'));
    expect(names, contains('Phi-3.5 mini'));
  });

  test('every entry is pinned to an exact, verifiable GGUF file', () {
    final hex40 = RegExp(r'^[0-9a-f]{40}$');
    final hex64 = RegExp(r'^[0-9a-f]{64}$');

    for (final model in curatedModels) {
      expect(model.fileName, endsWith('.gguf'), reason: model.id);
      expect(model.revision, matches(hex40), reason: model.id);
      expect(model.sha256, matches(hex64), reason: model.id);
      expect(model.sizeBytes, greaterThan(100 * 1000 * 1000), reason: model.id);
      expect(model.ramBytes, greaterThan(model.sizeBytes), reason: model.id);
      expect(
        model.downloadUrl.toString(),
        'https://huggingface.co/${model.repo}/resolve/${model.revision}/${model.fileName}',
      );
    }
  });

  test('ids and file names are unique, smallest model first', () {
    expect(curatedModels.map((m) => m.id).toSet(),
        hasLength(curatedModels.length));
    expect(curatedModels.map((m) => m.fileName).toSet(),
        hasLength(curatedModels.length));
    final sizes = curatedModels.map((m) => m.sizeBytes).toList();
    expect(sizes, orderedEquals([...sizes]..sort()));
    expect(curatedModels.where((m) => m.recommended), hasLength(1));
  });

  test('finds the catalog entry for a stored file name', () {
    final llama =
        curatedModels.firstWhere((m) => m.id.startsWith('llama-3.2-1b'));

    expect(curatedModelForFile(llama.fileName), same(llama));
    expect(curatedModelForFile('my-own-model.gguf'), isNull);
  });

  test('estimates RAM for imported models above the file size', () {
    const oneGb = 1000 * 1000 * 1000;

    expect(estimateRamBytes(oneGb), greaterThan(oneGb));
    expect(estimateRamBytes(oneGb), lessThan(2 * oneGb));
  });
}
