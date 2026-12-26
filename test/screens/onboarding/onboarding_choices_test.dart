import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/screens/onboarding/onboarding_screen.dart';
import 'package:freelexity/screens/settings/models/model_manager_screen.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/widgets/onboarding/onboarding_choice.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/small_phones.dart';
import '../../helpers/app/themed_app.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/llm/model_picker_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    useModelFolder();
  });

  Future<void> openChoices(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    usePhone(tester, small);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LocaleProvider(),
        child: themedApp(const OnboardingScreen(), locale: locale),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.dragFrom(const Offset(350, 400), const Offset(-340, 0));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  for (final (title, screen) in [
    ('On this phone', ModelManagerScreen),
    ('Claude', SettingsScreen),
  ]) {
    testWidgets('"$title" opens its set-up', (tester) async {
      await openChoices(tester);
      await tester.ensureVisible(find.text(title));
      await tester.tap(find.text(title));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(screen), findsOneWidget);
    });
  }

  for (final locale in [const Locale('en'), ...translatedLocales]) {
    testWidgets('the phone comes before Claude in ${locale.languageCode}', (
      tester,
    ) async {
      await openChoices(tester, locale: locale);

      final strings = stringsFor(locale.languageCode);
      final choices = tester.widgetList<OnboardingChoice>(
        find.byType(OnboardingChoice),
      );
      expect(
        [for (final choice in choices) '${choice.title}: ${choice.text}'],
        [
          '${strings.onboardingOnPhone}: ${strings.onboardingOnPhoneHint}',
          '${strings.onboardingClaude}: ${strings.onboardingClaudeHint}',
        ],
      );
      expectInSafeArea(tester, find.byType(OnboardingChoice).last, small);
      expect(tester.takeException(), isNull);
    });
  }
}
