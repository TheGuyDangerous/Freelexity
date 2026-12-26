import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/screens/settings/assistant_settings_screen.dart';
import 'package:freelexity/widgets/settings/language_settings_tile.dart';
import 'package:freelexity/widgets/settings/summarization_settings_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/settings_page.dart';

void main() {
  testWidgets('no tile hides its tap ripple', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await pumpSettings(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('has a summarization section', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await pumpSettings(tester);

    expect(find.text('Summarization'), findsOneWidget);
    expect(find.byType(SummarizationSettingsTile), findsOneWidget);
  });

  testWidgets('has a language section that switches the whole screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester);
    expect(find.text('Language'), findsOneWidget);
    expect(find.byType(LanguageSettingsTile), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-setting')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-fr')));
    await tester.pumpAndSettle();

    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Language'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LocaleProvider.prefsKey), 'fr');
  });

  testWidgets('leads to the voice assistant page on Android', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester);

    expect(find.text('Voice assistant'), findsOneWidget);
    await tester.tap(find.text('Freelexity as your assistant'));
    await tester.pumpAndSettle();

    expect(find.byType(AssistantSettingsScreen), findsOneWidget);
    expect(find.text('Set as digital assistant'), findsOneWidget);
  });

  testWidgets('has no voice assistant section on iOS', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester);

    expect(find.text('Freelexity as your assistant'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
