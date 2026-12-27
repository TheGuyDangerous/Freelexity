import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/screens/settings/models/model_manager_screen.dart';
import 'package:freelexity/services/llm/on_device/catalog/curated_model.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../app/pump.dart';
import '../l10n/l10n.dart';

CuratedModel catalogModel(String idPrefix) =>
    curatedModels.firstWhere((model) => model.id.startsWith(idPrefix));

Future<void> showModelManager(
  WidgetTester tester,
  ModelManagerController controller, {
  Locale? locale,
}) async {
  tester.view.physicalSize = const Size(1000, 8000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final screen = ModelManagerScreen(controller: controller);
  await tester.pumpWidget(
    locale == null
        ? MaterialApp(home: screen)
        : localizedApp(locale: locale, home: screen),
  );
  await pumpUntil(tester, () => controller.isLoaded);
  await tester.pump();
}

Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
