import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_installer.dart';
import 'package:freelexity/services/llm/on_device/storage/model_parts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/app/failures.dart';
import '../../../../helpers/llm/model_folder.dart';
import '../../../../helpers/llm/model_manager_fakes.dart';

void main() {
  final model = fakeCuratedModel();
  late ModelFolder folder;
  late ModelInstaller installer;
  late ModelParts parts;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    folder = await ModelFolder.create();
    installer = ModelInstaller(store: folder.store);
    parts = await folder.store.partsOf(model);
  });

  tearDown(() => folder.delete());

  Future<String?> selected() async =>
      (await LlmSettingsStore().load()).onDeviceModelFile;

  test('checks the file, stores it and selects the first model', () async {
    await folder.writePart(model.fileName, 0, fakeGgufBytes);

    await installer.install(model, parts);

    expect((await folder.store.list()).single.sizeBytes, model.sizeBytes);
    expect(await folder.store.usedBytes(), model.sizeBytes);
    expect(await selected(), model.fileName);
  });

  test('keeps the model that is already in use', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'other.gguf',
    });
    await folder.writePart(model.fileName, 0, fakeGgufBytes);

    await installer.install(model, parts);

    expect(await selected(), 'other.gguf');
  });

  test('deletes a file with wrong bytes', () async {
    final wrong = [...fakeGgufBytes]..last = 77;
    await folder.writePart(model.fileName, 0, wrong);

    await expectLater(
      installer.install(model, parts),
      downloadFailsWith(contains('corrupt')),
    );
    expect(await folder.store.usedBytes(), 0);
    expect(await selected(), isNull);
  });

  test('deletes a file that is too long', () async {
    await folder.writePart(model.fileName, 0, [...fakeGgufBytes, 1]);

    await expectLater(
      installer.install(model, parts),
      downloadFailsWith(contains('stopped early')),
    );
    expect(await folder.store.usedBytes(), 0);
  });
}
