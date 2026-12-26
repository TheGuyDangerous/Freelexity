import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/screens/settings/models/ram_fit.dart';
import 'package:freelexity/screens/settings/models/stored_model_commands.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/catalog/curated_model.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/speed/model_speed_store.dart';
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

  test('knows the last speed of each model and forgets deleted ones', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'mine.gguf');
    await const ModelSpeedStore().record('mine.gguf', 7.5);

    await controller.refresh();
    final mine = controller.importedModels.single;
    expect(controller.speedOf(mine), 7.5);

    await controller.delete(mine);
    expect(await const ModelSpeedStore().all(), isEmpty);
  });

  test('refresh reports models, storage, RAM and the selection', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'mine.gguf');
    await File(
      p.join(setup.modelsDir.path, 'Llama-3.2-1B-Instruct-Q4_K_M.gguf.part'),
    ).writeAsBytes(List.filled(33 * megabyte, 0));
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });

    expect(controller.isLoaded, isFalse);
    await controller.refresh();

    expect(controller.isLoaded, isTrue);
    expect(controller.importedModels.single.fileName, 'mine.gguf');
    expect(controller.usedBytes, fakeGgufBytes.length + 33 * megabyte);
    expect(controller.memoryInfo!.totalBytes, closeTo(8 * gigabyte, 1024));
    expect(controller.selectedFile, 'mine.gguf');
    expect(controller.isSelected(controller.importedModels.single), isTrue);
    final llama = curatedModels.firstWhere(
      (m) => m.fileName == 'Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    );
    expect(controller.storedFor(llama), isNull, reason: 'still downloading');
    expect(controller.partialBytesOf(llama), 32 * megabyte);
  });

  test('ramFit compares a model with the device RAM', () async {
    controller.dispose();
    controller = setup.createController(
      totalRam: 4 * gigabyte,
      freeRam: 1 * gigabyte,
    );
    expect(
      controller.ramFit(2 * gigabyte),
      RamFit.unknown,
      reason: 'before refresh',
    );

    await controller.refresh();

    expect(controller.ramFit(gigabyte ~/ 2), RamFit.fits);
    expect(controller.ramFit(2 * gigabyte), RamFit.tight);
    expect(controller.ramFit(3500 * 1000 * 1000), RamFit.tooLarge);
  });
}
