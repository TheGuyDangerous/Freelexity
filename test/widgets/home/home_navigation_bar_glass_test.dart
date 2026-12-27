import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/glass/fake_glass.dart';

void main() {
  late FakeGlass glass;
  setUp(() => glass = FakeGlass());

  testWidgets('iOS draws the tabs and changes the page', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();

    expect(find.byType(NavigationBar), findsNothing);
    expect(glass.look('tabs')['titles'], ['Search', 'Library', 'Settings']);
    expect(glass.look('tabs')['selected'], 0);

    final sent = glass.listen('tabs');
    await glass.change('tabs', 1);
    await phone.settle();
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect((sent.last.arguments as Map<Object?, Object?>)['selected'], 1);

    await glass.change('tabs', 2);
    await phone.settle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    await phone.closeApp();
  });

  testWidgets('a finger on the tabs belongs to iOS at once', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();

    await tester.tapAt(const Offset(20, 910));
    await tester.pump();
    expect(glass.count('acceptGesture'), 0);

    final finger = await tester.startGesture(const Offset(215, 910));
    await tester.pump();
    expect(glass.count('acceptGesture'), 1);
    await finger.up();
    await phone.closeApp();
  });
}
