import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_view_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/speed/model_speed_store.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

import 'package:freelexity/screens/settings/models/ram_fit.dart';
import 'package:freelexity/screens/settings/models/stored_model_commands.dart';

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

  test('knows the last speed of each model and forgets deleted ones', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'mine.gguf');
    await const ModelSpeedStore().record('mine.gguf', 7.5);

    await vm.refresh();
    final mine = vm.importedModels.single;
    expect(vm.speedOf(mine), 7.5);

    await vm.delete(mine);
    expect(await const ModelSpeedStore().all(), isEmpty);
  });

  test('refresh reports models, storage, RAM and the selection', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'mine.gguf');
    await File(
      p.join(setup.modelsDir.path, 'Llama-3.2-1B-Instruct-Q4_K_M.gguf.part'),
    ).writeAsBytes(List.filled(300, 0));
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });

    expect(vm.isLoaded, isFalse);
    await vm.refresh();

    expect(vm.isLoaded, isTrue);
    expect(vm.importedModels.single.fileName, 'mine.gguf');
    expect(vm.usedBytes, fakeGgufBytes.length + 300);
    expect(vm.memoryInfo!.totalBytes, closeTo(8 * gigabyte, 1024));
    expect(vm.selectedFile, 'mine.gguf');
    expect(vm.isSelected(vm.importedModels.single), isTrue);
    final llama = curatedModels.firstWhere(
      (m) => m.fileName == 'Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    );
    expect(vm.storedFor(llama), isNull, reason: 'still downloading');
    expect(vm.partialBytesOf(llama), 300);
  });

  test('ramFit compares a model with the device RAM', () async {
    vm.dispose();
    vm = setup.createViewModel(totalRam: 4 * gigabyte, freeRam: 1 * gigabyte);
    expect(vm.ramFit(2 * gigabyte), RamFit.unknown, reason: 'before refresh');

    await vm.refresh();

    expect(vm.ramFit(gigabyte ~/ 2), RamFit.fits);
    expect(vm.ramFit(2 * gigabyte), RamFit.tight);
    expect(vm.ramFit(3500 * 1000 * 1000), RamFit.tooLarge);
  });

  test('writes its messages in the app language', () async {
    useLocale('es');
    final model = fakeCuratedModel();

    await vm.download(model);
    expect(vm.takeMessage(), '${model.name} está listo.');

    final stored = vm.storedFor(model)!;
    await vm.load(stored);
    expect(vm.takeMessage(), '${stored.displayName} está cargado.');
    await vm.unload();
    expect(
      vm.takeMessage(),
      'Modelo liberado; su memoria vuelve a estar disponible.',
    );
  });
}
