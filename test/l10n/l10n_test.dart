import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';

import '../helpers/l10n.dart';

void main() {
  tearDown(() => L10n.current = L10n.fallback);

  test('every supported language has its own strings', () {
    for (final locale in L10n.supportedLocales) {
      final strings = lookupAppLocalizations(locale);
      expect(strings.localeName, locale.languageCode);
    }
    expect(stringsFor('es').navSettings, isNot(stringsFor('en').navSettings));
  });

  test('outside the widget tree, strings are English until the app starts', () {
    expect(L10n.current.localeName, 'en');
    expect(L10n.current.navSearch, 'Search');
  });

  testWidgets('context.l10n falls back to English without the app delegates', (
    tester,
  ) async {
    late AppLocalizations strings;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        home: Builder(
          builder: (context) {
            strings = context.l10n;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(strings.localeName, 'en');
  });

  for (final locale in translatedLocales) {
    testWidgets('the app delegates give widgets and L10n.current the '
        '${locale.languageCode} strings', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        localizedApp(
          locale: locale,
          home: Builder(
            builder: (inner) {
              context = inner;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(context.l10n.localeName, locale.languageCode);
      expect(L10n.current.localeName, locale.languageCode);
      // Material's own strings follow too.
      expect(
        MaterialLocalizations.of(context).cancelButtonLabel,
        isNot(const DefaultMaterialLocalizations().cancelButtonLabel),
      );
    });
  }

  testWidgets('L10n.current follows a change of language', (tester) async {
    await tester.pumpWidget(
      localizedApp(locale: const Locale('es'), home: const SizedBox()),
    );
    expect(L10n.current.localeName, 'es');

    await tester.pumpWidget(
      localizedApp(locale: const Locale('hi'), home: const SizedBox()),
    );
    expect(L10n.current.localeName, 'hi');
  });
}
