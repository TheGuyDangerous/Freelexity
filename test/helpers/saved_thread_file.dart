import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'library_page.dart';
import 'route_recorder.dart';

Future<void> waitForPush(WidgetTester tester, RouteRecorder routes) async {
  for (var i = 0; i < 50 && routes.pushed.isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

Future<void> saveThreadFile(WidgetTester tester, String contents) async {
  final dir = (await tester.runAsync(
    () => Directory.systemTemp.createTemp('library_test'),
  ))!;
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/thread.json');
  await tester.runAsync(() => file.writeAsString(contents));
  SharedPreferences.setMockInitialValues({
    'saved_threads': [entry('Saved jaguar', savedTimestamp, path: file.path)],
  });
}

Future<List<Widget>> openSavedJaguar(WidgetTester tester) async {
  final routes = RouteRecorder();
  await pumpLibrary(tester, routes: routes);
  await tester.tap(find.text('Saved jaguar'));
  await waitForPush(tester, routes);
  return routes.pages;
}
