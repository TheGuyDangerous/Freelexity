import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/route_recorder.dart';
import 'library_page.dart';
import 'thread_file.dart';

Future<void> waitForPush(WidgetTester tester, RouteRecorder routes) async {
  for (var i = 0; i < 50 && routes.pushed.isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

void saveThreadFile(String contents) {
  SharedPreferences.setMockInitialValues({
    'saved_threads': [
      entry('Saved jaguar', savedTimestamp, path: threadFile(contents)),
    ],
  });
}

Future<List<Widget>> openSavedJaguar(WidgetTester tester) async {
  final routes = RouteRecorder();
  await pumpLibrary(tester, routes: routes);
  await tester.tap(find.text('Saved jaguar'));
  await waitForPush(tester, routes);
  return routes.pages;
}
