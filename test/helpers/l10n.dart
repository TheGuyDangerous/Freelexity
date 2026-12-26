import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';

/// The languages besides English.
const translatedLocales = [Locale('es'), Locale('fr'), Locale('hi')];

/// The app's strings in [languageCode].
AppLocalizations stringsFor(String languageCode) =>
    lookupAppLocalizations(Locale(languageCode));

/// A MaterialApp shown in [locale] and wired like the real app.
Widget localizedApp({
  required Widget home,
  Locale locale = L10n.fallbackLocale,
  ThemeData? theme,
}) {
  return MaterialApp(
    locale: locale,
    theme: theme,
    localizationsDelegates: L10n.delegates,
    supportedLocales: L10n.supportedLocales,
    builder: L10n.sync,
    home: home,
  );
}

/// Points [L10n.current] at [languageCode] until the test ends, for code
/// that builds its messages outside the widget tree.
AppLocalizations useLocale(String languageCode) {
  final strings = stringsFor(languageCode);
  L10n.current = strings;
  addTearDown(() => L10n.current = L10n.fallback);
  return strings;
}

/// Makes the test window the size of a small phone (360 x 740 dp), where
/// long translations are most likely to overflow.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
