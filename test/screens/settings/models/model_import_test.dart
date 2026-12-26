import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_import.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/services/llm/on_device/storage/gguf_file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController();
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  test('imports a picked GGUF and removes the picker copy', () async {
    final picked = await writeTempGguf(setup.root, 'picked.gguf');
    setup.picker.next = PickedFile(path: picked, isTemporaryCopy: true);

    await controller.importModel();

    expect(controller.importedModels.single.fileName, 'picked.gguf');
    expect(await File(picked).exists(), isFalse);
    expect(await savedModelFile(), 'picked.gguf');
    expect(controller.isImporting, isFalse);
  });

  test('keeps a picked file that is the user\'s original', () async {
    final picked = await writeTempGguf(setup.root, 'original.gguf');
    setup.picker.next = PickedFile(path: picked, isTemporaryCopy: false);

    await controller.importModel();

    expect(await File(picked).exists(), isTrue);
  });

  test('cancelling the picker changes nothing', () async {
    await controller.importModel();

    expect(setup.picker.calls, 1);
    expect(controller.importedModels, isEmpty);
    expect(controller.isImporting, isFalse);
    expect(controller.takeMessage(), isNull);
  });

  test('rejects a file that is not GGUF', () async {
    final bad = File(p.join(setup.root.path, 'notes.gguf'))
      ..writeAsStringSync('hello');
    setup.picker.next = PickedFile(path: bad.path, isTemporaryCopy: false);

    await controller.importModel();

    expect(controller.importedModels, isEmpty);
    expect(controller.takeMessage(), contains('not a GGUF model file'));
  });

  test('can import again after the list could not be read', () async {
    File(setup.modelsDir.path).writeAsStringSync('in the way');

    await expectLater(
      controller.importModel(),
      throwsA(isA<FileSystemException>()),
    );

    expect(controller.isImporting, isFalse);
  });
}
