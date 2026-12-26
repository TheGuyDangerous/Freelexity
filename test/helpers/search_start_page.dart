import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/widgets/search/search_initial_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'route_recorder.dart';

Future<void> pumpSearchStart(
  WidgetTester tester, {
  Locale? locale,
  RouteRecorder? routes,
}) {
  SharedPreferences.setMockInitialValues({});
  return tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: L10n.delegates,
      supportedLocales: L10n.supportedLocales,
      builder: L10n.sync,
      navigatorObservers: [?routes],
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
