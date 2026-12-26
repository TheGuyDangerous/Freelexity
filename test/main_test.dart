import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/main.dart';
import 'package:freelexity/screens/splash_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => L10n.current = L10n.fallback);

  Future<Locale> pumpApp(
    WidgetTester tester,
    List<Locale> deviceLocales,
  ) async {
    tester.platformDispatcher.localesTestValue = deviceLocales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final localeProvider = await LocaleProvider.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider.value(value: localeProvider),
        ],
        child: const MyApp(),
      ),
    );
    final locale = Localizations.localeOf(
      tester.element(find.byType(SplashScreen)),
    );
    // Unmount before the splash timer fires and opens onboarding.
    await tester.pumpWidget(const SizedBox());
    return locale;
  }

  testWidgets('MyApp shows the device language when the app has it', (
    tester,
  ) async {
    final locale = await pumpApp(tester, const [Locale('fr', 'CA')]);

    expect(locale.languageCode, 'fr');
    expect(L10n.current.localeName, 'fr');
  });

  testWidgets('MyApp picks the first device language it has', (tester) async {
    final locale = await pumpApp(tester, const [
      Locale('de'),
      Locale('hi', 'IN'),
    ]);

    expect(locale.languageCode, 'hi');
  });

  testWidgets('MyApp falls back to English for other device languages', (
    tester,
  ) async {
    final locale = await pumpApp(tester, const [Locale('de', 'DE')]);

    expect(locale.languageCode, 'en');
    expect(L10n.current.localeName, 'en');
  });

  testWidgets('MyApp uses the language picked in settings over the device', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'es'});

    final locale = await pumpApp(tester, const [Locale('fr', 'FR')]);

    expect(locale, const Locale('es'));
    expect(L10n.current.localeName, 'es');
  });
}
