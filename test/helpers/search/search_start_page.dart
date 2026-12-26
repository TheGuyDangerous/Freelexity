import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/search_initial_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/route_recorder.dart';
import '../l10n/l10n.dart';
import '../llm/chosen_model.dart';

Future<void> pumpSearchStart(
  WidgetTester tester, {
  Locale? locale,
  RouteRecorder? routes,
}) {
  SharedPreferences.setMockInitialValues(chosenModel);
  return tester.pumpWidget(
    localizedApp(
      locale: locale,
      observers: [?routes],
      home: const Scaffold(body: SearchInitialView()),
    ),
  );
}

List<ScrollController> suggestionRows(WidgetTester tester) {
  return tester
      .widgetList<ListView>(find.byType(ListView))
      .map((list) => list.controller!)
      .toList();
}
