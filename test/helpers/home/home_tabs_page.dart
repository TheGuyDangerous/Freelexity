import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../app/fake_phone.dart';

const allSettingsScreen = Size(1000, 4000);

Future<void> openTab(FakePhone phone, String name) async {
  await phone.tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(name)),
  );
  await phone.settle();
}
