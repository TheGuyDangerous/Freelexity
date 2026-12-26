import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/license/license_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/l10n/l10n.dart';

void main() {
  const note = Key('license-translation-note');

  testWidgets('shows the English license without a translation note', (
    tester,
  ) async {
    await tester.pumpWidget(localizedApp(home: const LicenseScreen()));

    expect(find.text('License'), findsOneWidget);
    expect(find.text('Freelexity License'), findsOneWidget);
    expect(
      find.text('Copyright (c) ${DateTime.now().year} Sannidhya Dubey'),
      findsOneWidget,
    );
    expect(find.byKey(note), findsNothing);
  });

  for (final locale in translatedLocales) {
    testWidgets('translates the license in ${locale.languageCode} and says '
        'the English text applies', (tester) async {
      usePhoneSize(tester);
      final strings = stringsFor(locale.languageCode);
      await tester.pumpWidget(
        localizedApp(locale: locale, home: const LicenseScreen()),
      );

      expect(find.text(strings.licenseTitle), findsOneWidget);
      expect(find.text(strings.licenseHeading('Freelexity')), findsOneWidget);
      expect(find.text(strings.licenseGrant), findsOneWidget);
      expect(find.text(strings.licenseCondition2), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(note), 300);
      expect(
        tester.widget<Text>(find.byKey(note)).data,
        strings.licenseTranslationNote,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
