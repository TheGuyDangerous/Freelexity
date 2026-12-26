import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_view_model.dart';
import 'package:freelexity/services/llm/on_device/storage/gguf_file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

import 'package:freelexity/screens/settings/models/model_import.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ModelManagerSetup setup;
  late ModelManagerViewModel vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    vm = setup.createViewModel();
  });

  tearDown(() {
    vm.dispose();
    setup.deleteFiles();
  });

  test('imports a picked GGUF and removes the picker copy', () async {
    final picked = await writeTempGguf(setup.root, 'picked.gguf');
    setup.picker.next = PickedFile(path: picked, isTemporaryCopy: true);

    await vm.importModel();

    expect(vm.importedModels.single.fileName, 'picked.gguf');
    expect(await File(picked).exists(), isFalse);
    expect(await savedModelFile(), 'picked.gguf');
    expect(vm.isImporting, isFalse);
  });

  test('keeps a picked file that is the user\'s original', () async {
    final picked = await writeTempGguf(setup.root, 'original.gguf');
    setup.picker.next = PickedFile(path: picked, isTemporaryCopy: false);

    await vm.importModel();

    expect(await File(picked).exists(), isTrue);
  });

  test('cancelling the picker changes nothing', () async {
    await vm.importModel();

    expect(setup.picker.calls, 1);
    expect(vm.importedModels, isEmpty);
    expect(vm.isImporting, isFalse);
    expect(vm.takeMessage(), isNull);
  });

  test('rejects a file that is not GGUF', () async {
    final bad = File(p.join(setup.root.path, 'notes.gguf'))
      ..writeAsStringSync('hello');
    setup.picker.next = PickedFile(path: bad.path, isTemporaryCopy: false);

    await vm.importModel();

    expect(vm.importedModels, isEmpty);
    expect(vm.takeMessage(), contains('not a GGUF model file'));
  });
}
