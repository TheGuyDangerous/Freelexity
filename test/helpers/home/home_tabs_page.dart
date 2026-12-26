import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/search/api_key_input.dart';
import 'package:material_ui/material_ui.dart';

import '../app/fake_phone.dart';

const allSettingsScreen = Size(1000, 4000);

final groqKey = find.descendant(
  of: find.widgetWithText(ApiKeyInput, 'Groq API Key'),
  matching: find.byType(TextField),
);

Future<void> openTab(FakePhone phone, String name) async {
  await phone.tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(name)),
  );
  await phone.settle();
}
