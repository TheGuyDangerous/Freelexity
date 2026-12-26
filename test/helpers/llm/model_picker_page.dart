import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/widgets/model_picker/model_button.dart';
import 'package:freelexity/widgets/model_picker/model_group.dart';
import 'package:freelexity/widgets/model_picker/model_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/plugin_mocks.dart';
import '../app/pump.dart';
import '../app/themed_app.dart';

void useModelFolder() {
  final dir = Directory.systemTemp.createTempSync('model_picker');
  addTearDown(() => dir.deleteSync(recursive: true));
  mockDocumentsFolder(dir.path);
}

Future<void> pumpModelButton(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  useModelFolder();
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
  await waitForModelSheet(tester);
  await tester.pumpAndSettle();
}

Future<void> waitForModelSheet(WidgetTester tester) async {
  await pumpUntil(tester, () => find.byType(ModelGroup).evaluate().isNotEmpty);
  await tester.pump(const Duration(seconds: 1));
}

Future<void> chooseModel(WidgetTester tester, String id) async {
  final model = find.byKey(Key('model-$id'));
  await tester.scrollUntilVisible(
    model,
    100,
    scrollable: find.descendant(
      of: find.byType(ModelSheet),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.tap(model);
  await tester.pumpAndSettle();
}
