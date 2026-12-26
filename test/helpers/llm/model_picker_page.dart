import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/widgets/model_picker/model_button.dart';
import 'package:freelexity/widgets/model_picker/model_group.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/plugin_mocks.dart';
import '../app/pump.dart';
import '../app/themed_app.dart';

Future<void> pumpModelButton(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  final dir = Directory.systemTemp.createTempSync('model_picker');
  addTearDown(() => dir.deleteSync(recursive: true));
  mockDocumentsFolder(dir.path);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => LocaleProvider(),
      child: themedApp(
        locale: locale,
        const Scaffold(body: Center(child: ModelButton())),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openModelSheet(WidgetTester tester) async {
  await tester.tap(find.byType(ModelButton));
  await tester.pumpAndSettle();
  await pumpUntil(tester, () => find.byType(ModelGroup).evaluate().isNotEmpty);
  await tester.pumpAndSettle();
}

Future<void> chooseModel(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(Key('model-$id')));
  await tester.pumpAndSettle();
}
