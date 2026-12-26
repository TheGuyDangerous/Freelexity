import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/license/license_screen.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_screen.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app/fake_phone.dart';
import '../helpers/app/small_phones.dart';
import '../helpers/app/themed_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final phone in [proMax, small, landscape]) {
    testWidgets('an empty library offers to search on an ${phone.name}', (
      tester,
    ) async {
      usePhone(tester, phone);
      final fake = FakePhone(tester);
      await fake.openApp(screen: phone.size);
      await tester.tap(find.text('Library'));
      await fake.settle();
      tester.takeException();

      final button = find.widgetWithText(FilledButton, 'Start Searching');
      await tester.ensureVisible(button);
      await fake.settle();
      expect(button.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(button).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top),
      );
      await fake.closeApp();
    });
  }

  testWidgets('the search bar stays clear of the Dynamic Island', (
    tester,
  ) async {
    usePhone(tester, landscape);
    final phone = FakePhone(tester);
    await phone.openApp(screen: landscape.size);

    expectInSafeArea(tester, find.byType(CustomSearchBar), landscape);
    expect(tester.takeException(), isNull);
    await phone.closeApp();
  });

  for (final (name, screen) in [
    ('license', const LicenseScreen()),
    ('summarization', const SummarizationSettingsScreen()),
  ]) {
    testWidgets('the $name text stays clear of the Dynamic Island', (
      tester,
    ) async {
      usePhone(tester, landscape);
      await tester.pumpWidget(themedApp(screen));
      await tester.pumpAndSettle();

      final texts = find.descendant(
        of: find.byType(Scrollable).first,
        matching: find.byType(Text),
      );
      expect(texts, findsWidgets);
      for (final element in texts.evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.left, greaterThanOrEqualTo(landscape.safeArea.left));
        expect(
          rect.right,
          lessThanOrEqualTo(landscape.size.width - landscape.safeArea.right),
        );
      }
    });
  }
}
