import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/app_strings_sync.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

const translatedLocales = [Locale('es'), Locale('fr'), Locale('hi')];

AppLocalizations stringsFor(String languageCode) =>
    lookupAppLocalizations(Locale(languageCode));

Widget localizedApp({
  required Widget home,
  Locale? locale = L10n.fallbackLocale,
  ThemeData? theme,
  List<NavigatorObserver> observers = const [],
}) {
  return MaterialApp(
    locale: locale,
    theme: theme,
    localizationsDelegates: L10n.delegates,
    supportedLocales: L10n.supportedLocales,
    builder: (context, child) => AppStringsSync(child: child!),
    navigatorObservers: observers,
    home: home,
  );
}

AppLocalizations useLocale(String languageCode) {
  final strings = stringsFor(languageCode);
  L10n.current = strings;
  addTearDown(() => L10n.current = L10n.fallback);
  return strings;
}

void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
