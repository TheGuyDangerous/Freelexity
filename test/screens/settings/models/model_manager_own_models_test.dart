import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/model_loader.dart';
import 'package:freelexity/services/llm/on_device/storage/gguf_file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/pump.dart';
import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController(
      totalRam: 4000000000,
      freeRam: 1500000000,
    );
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  testWidgets('imports, loads, unloads and deletes a custom model', (
    tester,
  ) async {
    final picked = File(p.join(setup.root.path, 'custom.gguf'))
      ..writeAsBytesSync(fakeGgufBytes);
    setup.picker.next = PickedFile(path: picked.path, isTemporaryCopy: false);
    await showModelManager(tester, controller);

    await tester.tap(find.byKey(const Key('import-model')));
    await pumpUntil(
      tester,
      () => find.byKey(const Key('imported-custom.gguf')).evaluate().isNotEmpty,
    );
    expect(
      find.byKey(const Key('in-use-custom.gguf')),
      findsOneWidget,
      reason: 'the first model is selected automatically',
    );
    expect(
      (await tester.runAsync(() => LlmSettingsStore().load()))!
          .onDeviceModelFile,
      'custom.gguf',
    );

    await tester.tap(find.byKey(const Key('load-custom.gguf')));
    await pumpUntil(tester, () => setup.host.state == ModelLoadState.loaded);
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('loaded-model'))).data,
      'custom.gguf',
    );

    await tester.tap(find.byKey(const Key('unload-custom.gguf')));
    await pumpUntil(tester, () => setup.host.state == ModelLoadState.unloaded);

    await tester.tap(find.byKey(const Key('delete-custom.gguf')));
    await tester.pumpAndSettle();
    expect(find.text('Delete custom.gguf?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-delete')));
    await pumpUntil(
      tester,
      () => find.byKey(const Key('imported-custom.gguf')).evaluate().isEmpty,
    );
    expect(
      File(p.join(setup.modelsDir.path, 'custom.gguf')).existsSync(),
      isFalse,
    );
  });
}
