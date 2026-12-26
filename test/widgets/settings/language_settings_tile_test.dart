import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/widgets/settings/language_settings_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => L10n.current = L10n.fallback);

  /// An app that, like the real one, is shown in the provider's language.
  Future<LocaleProvider> pumpTile(WidgetTester tester, {Locale? chosen}) async {
    final provider = LocaleProvider(chosen);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: Consumer<LocaleProvider>(
          builder: (context, locales, _) => MaterialApp(
            locale: locales.locale,
            localizationsDelegates: L10n.delegates,
            supportedLocales: L10n.supportedLocales,
            builder: L10n.sync,
            home: const Scaffold(body: LanguageSettingsTile()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return provider;
  }

  Future<void> choose(WidgetTester tester, String option) async {
    await tester.tap(find.byKey(const Key('language-setting')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('language-$option')));
    await tester.pumpAndSettle();
  }

  Future<String?> saved() async => (await SharedPreferences.getInstance())
      .getString(LocaleProvider.prefsKey);

  testWidgets('says the app follows the phone language by default', (
    tester,
  ) async {
    await pumpTile(tester);

    expect(find.text('App language'), findsOneWidget);
    expect(find.text('System default (English)'), findsOneWidget);
  });

  testWidgets('lists the system default and each language by its own name', (
    tester,
  ) async {
    await pumpTile(tester, chosen: const Locale('fr'));
    await tester.tap(find.byKey(const Key('language-setting')));
    await tester.pumpAndSettle();

    // The dialog is in French, the language names in their own languages.
    expect(find.text('Choisir la langue'), findsOneWidget);
    expect(find.text('Langue du système'), findsOneWidget);
    for (final name in ['English', 'Español', 'Français', 'हिन्दी']) {
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(name),
        ),
        findsOneWidget,
        reason: name,
      );
    }
    final french = tester.widget<RadioGroup<String>>(
      find.byType(RadioGroup<String>),
    );
    expect(french.groupValue, 'fr');
  });

  testWidgets('picking a language switches the app to it and saves it', (
    tester,
  ) async {
    final provider = await pumpTile(tester);

    await choose(tester, 'es');

    expect(find.byType(AlertDialog), findsNothing);
    expect(provider.locale, const Locale('es'));
    expect(await saved(), 'es');
    // The tile itself is now in Spanish.
    expect(find.text('Idioma de la app'), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);
    expect(L10n.current.localeName, 'es');
  });

  testWidgets('picking the system default goes back to the phone language', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'hi'});
    final provider = await pumpTile(tester, chosen: const Locale('hi'));
    expect(find.text('ऐप की भाषा'), findsOneWidget);

    await choose(tester, 'system');

    expect(provider.locale, isNull);
    expect(await saved(), isNull);
    expect(find.text('System default (English)'), findsOneWidget);
  });

  testWidgets('closing the dialog keeps the language', (tester) async {
    final provider = await pumpTile(tester, chosen: const Locale('fr'));
    await tester.tap(find.byKey(const Key('language-setting')));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(provider.locale, const Locale('fr'));
  });

  for (final locale in translatedLocales) {
    testWidgets('fits a small phone in ${locale.languageCode}', (tester) async {
      usePhoneSize(tester);
      await pumpTile(tester, chosen: locale);
      await tester.tap(find.byKey(const Key('language-setting')));
      await tester.pumpAndSettle();

      expect(
        find.text(stringsFor(locale.languageCode).settingsLanguageTitle),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
