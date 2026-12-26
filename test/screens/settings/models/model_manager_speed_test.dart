import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/services/llm/on_device/speed/model_speed_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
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

  testWidgets('shows how fast a model wrote on this phone', (tester) async {
    await tester.runAsync(() async {
      await setup.modelsDir.create(recursive: true);
      await writeTempGguf(setup.modelsDir, 'mine.gguf');
      await const ModelSpeedStore().record('mine.gguf', 6.34);
    });
    await showModelManager(tester, controller, locale: const Locale('fr'));

    expect(find.text(stringsFor('fr').modelsSpeed('6,3')), findsOneWidget);

    setup.runtime
      ..replyTokens = 90
      ..replyTime = const Duration(seconds: 10);
    await tester.runAsync(
      () => setup.host.generate(
        modelPath: p.join(setup.modelsDir.path, 'mine.gguf'),
        system: 's',
        user: 'u',
        maxTokens: 64,
      ),
    );
    await tester.pump();

    expect(find.text(stringsFor('fr').modelsSpeed('9,0')), findsOneWidget);
  });
}
