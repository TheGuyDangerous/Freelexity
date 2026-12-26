import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';

Future<void> openLoadingScreen(
  WidgetTester tester,
  Locale locale, {
  String? savedThreadPath,
}) async {
  await tester.pumpWidget(
    localizedApp(locale: locale, home: const Text('home')),
  );
  final page = MaterialPageRoute<void>(
    builder: (_) =>
        ThreadLoadingScreen(query: 'jaguar', savedThreadPath: savedThreadPath),
  );
  unawaited(Navigator.of(tester.element(find.text('home'))).push(page));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> finishLoading(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
}

List<Object?> shownToasts(List<MethodCall> calls) => calls
    .where((call) => call.method == 'showToast')
    .map((call) => (call.arguments as Map)['msg'])
    .toList();
