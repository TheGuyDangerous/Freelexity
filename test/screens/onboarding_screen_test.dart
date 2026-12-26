import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/onboarding_screen.dart';

import '../helpers/l10n.dart';

void main() {
  Future<void> pumpOnboarding(WidgetTester tester, Locale locale) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      localizedApp(locale: locale, home: const OnboardingScreen()),
    );
    // The Lottie animations repeat, so the screen never settles.
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('welcomes the user in English', (tester) async {
    await pumpOnboarding(tester, const Locale('en'));

    expect(
      find.text('Welcome to Freelexity', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Setup your API keys', skipOffstage: false),
      findsOneWidget,
    );
  });

  for (final locale in translatedLocales) {
    testWidgets('shows every page in ${locale.languageCode}', (tester) async {
      final strings = stringsFor(locale.languageCode);
      await pumpOnboarding(tester, locale);

      // LiquidSwipe builds the page on screen and the one under it.
      for (final text in [
        strings.onboardingWelcomeTitle('Freelexity'),
        strings.onboardingWelcomeBody,
        strings.onboardingKeysTitle,
        strings.onboardingKeysBody,
      ]) {
        expect(
          find.text(text, skipOffstage: false),
          findsOneWidget,
          reason: text,
        );
      }
      expect(
        find.text('Setup your API keys', skipOffstage: false),
        findsNothing,
      );

      // Swipe to the second page, which uncovers the last one.
      await tester.dragFrom(const Offset(350, 600), const Offset(-340, 0));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
        find.text(strings.onboardingAiTitle, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.text(strings.onboardingAiBody, skipOffstage: false),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
