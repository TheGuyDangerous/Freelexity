import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/settings/search_provider_settings_page.dart';

void main() {
  for (final locale in translatedLocales) {
    testWidgets('speaks ${locale.languageCode} and fits a phone', (
      tester,
    ) async {
      usePhoneSize(tester);
      final strings = stringsFor(locale.languageCode);
      await pumpProviderSettings(tester, locale: locale);

      expect(find.text(strings.settingsSearchProvider), findsOneWidget);
      expect(find.text('Search provider'), findsNothing);
      expect(find.text(strings.settingsBraveDescription), findsOneWidget);

      await tester.tap(find.text('Google'));
      await tester.pumpAndSettle();
      expect(find.text(strings.settingsGoogleDescription), findsOneWidget);
      expect(find.text(strings.settingsGoogleSlowHint), findsOneWidget);
      expect(find.text(strings.settingsSwitchedToGoogle), findsOneWidget);

      await tester.tap(find.text('Brave'));
      await tester.pumpAndSettle();
      expect(
        find.text(strings.settingsSwitchedToBraveNeedsKey),
        findsOneWidget,
      );

      await pumpProviderSettings(
        tester,
        initial: SearchProviderType.google,
        hasBraveApiKey: true,
        locale: locale,
      );
      await tester.tap(find.text('Brave'));
      await tester.pumpAndSettle();
      expect(find.text(strings.settingsSwitchedToBrave), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
