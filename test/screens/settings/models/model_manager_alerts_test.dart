import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/widgets/common/glass/glass_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/pump.dart';
import '../../../helpers/glass/fake_alert.dart';
import '../../../helpers/glass/fake_glass.dart';
import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  final qwen = catalogModel('qwen2.5-0.5b');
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

  Future<void> press(WidgetTester tester, String text) async {
    final button = find.byWidgetPredicate(
      (widget) => widget is GlassButton && widget.text.startsWith(text),
    );
    tester.widget<GlassButton>(button.first).onPressed!();
    await tapAndSettle(tester, find.byType(AppBar));
  }

  for (final (answer, calls) in [
    (0, ['enqueue ${qwen.id} on Wi-Fi']),
    (1, ['enqueue ${qwen.id}']),
    (2, isEmpty),
  ]) {
    testWidgets('mobile data, answer $answer', (tester) async {
      FakeGlass();
      final alert = FakeAlert(answer: answer);
      setup.fakes.network.change(mobile: true);
      await showModelManager(tester, controller);

      await press(tester, 'Download');

      expect(alert.titles, ['Wait for Wi-Fi', 'Use mobile data', 'Cancel']);
      expect(setup.fakes.downloader.calls, calls);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  }

  for (final (answer, left) in [(0, 1), (1, 0)]) {
    testWidgets('deleting a model, answer $answer', (tester) async {
      setup.modelsDir.createSync();
      File('${setup.modelsDir.path}/mine.gguf').writeAsBytesSync(fakeGgufBytes);
      FakeGlass();
      final alert = FakeAlert(answer: answer);
      await showModelManager(tester, controller);

      await press(tester, 'Delete');

      expect(alert.look['title'], 'Delete mine.gguf?');
      expect(alert.titles, ['Cancel', 'Delete']);
      await pumpUntil(tester, () => controller.importedModels.length == left);
    });
  }
}
