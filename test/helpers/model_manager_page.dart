import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/model_manager_screen.dart';
import 'package:freelexity/screens/settings/model_manager_view_model.dart';
import 'package:freelexity/services/llm/on_device/model_catalog.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'pump.dart';

import 'package:freelexity/services/llm/on_device/curated_model.dart';

CuratedModel catalogModel(String idPrefix) =>
    curatedModels.firstWhere((model) => model.id.startsWith(idPrefix));

Future<void> showModelManager(
  WidgetTester tester,
  ModelManagerViewModel vm, {
  Locale? locale,
}) async {
  tester.view.physicalSize = const Size(1000, 8000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final screen = ModelManagerScreen(viewModel: vm);
  await tester.pumpWidget(
    locale == null
        ? MaterialApp(home: screen)
        : localizedApp(locale: locale, home: screen),
  );
  await pumpUntil(tester, () => vm.isLoaded);
  await tester.pump();
}
