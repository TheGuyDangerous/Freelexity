import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:iconsax/iconsax.dart';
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
    final tabs = glass.look('tabs')['tabs']! as List<Object?>;
    expect(
      [for (final tab in tabs) (tab! as Map<Object?, Object?>)['title']],
      ['Search', 'Library', 'Settings'],
    );
    expect(
      [for (final tab in tabs) (tab! as Map<Object?, Object?>)['icon']],
      [
        Iconsax.search_normal.codePoint,
        Iconsax.book_1.codePoint,
        Iconsax.setting_2.codePoint,
      ],
    );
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

    for (final beside in [60.0, 370.0]) {
      await tester.tapAt(Offset(beside, 910));
      await tester.pump();
    }
    expect(glass.count('acceptGesture'), 0);

    final finger = await tester.startGesture(const Offset(215, 910));
    await tester.pump();
    expect(glass.count('acceptGesture'), 1);
    await finger.up();
    await phone.closeApp();
  });
}
