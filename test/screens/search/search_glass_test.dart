import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/home/home_navigation_bar.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:freelexity/widgets/search/search_initial_view.dart';
import 'package:freelexity/widgets/search/start/search_suggestions.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/glass/fake_glass.dart';

void main() {
  final box = find.byType(CustomSearchBar);
  setUp(FakeGlass.new);

  testWidgets('the box floats over the page and above the tabs', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await phone.openApp();

    final page = tester.getRect(find.byType(SearchInitialView));
    expect(page, Offset.zero & const Size(430, 932));
    expect(
      tester.getRect(box).bottom,
      lessThan(tester.getRect(find.byType(HomeNavigationBar)).top),
    );
    expect(
      tester.getRect(find.byType(SearchSuggestions)).bottom,
      lessThan(tester.getRect(box).top),
    );
    await phone.closeApp();
  });

  testWidgets('a tap beside the text opens the keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();

    await tester.tapAt(tester.getRect(box).topCenter + const Offset(0, 3));
    await phone.settle();
    expect(phone.keyboardOpen, isTrue);
    expect(phone.isInView(box), isTrue);
    await phone.closeApp();
  });

  testWidgets('a tap beside the text keeps the keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await phone.openKeyboard(find.byType(TextField));

    final beside = tester.getRect(box).topCenter + const Offset(0, 3);
    final finger = await tester.startGesture(beside);
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isTrue);
    await finger.up();
    await phone.settle();
    expect(phone.keyboardOpen, isTrue);
    await phone.closeApp();
  });

  for (final (screen, keyboard) in [
    (const Size(375, 667), 260.0),
    (const Size(844, 390), 209.0),
  ]) {
    testWidgets('fits a screen of $screen with the keyboard', (tester) async {
      final phone = FakePhone(tester);
      await phone.openApp(screen: screen, keyboard: keyboard);
      await phone.openKeyboard(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'one\ntwo');
      await phone.settle();

      expect(tester.takeException(), isNull);
      expect(phone.isInView(box), isTrue);
      await phone.closeApp();
    });
  }
}
