import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/widgets/settings/language_settings_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<LocaleProvider> pumpLanguageTile(
  WidgetTester tester, {
  Locale? chosen,
}) async {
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

Future<void> openLanguageDialog(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('language-setting')));
  await tester.pumpAndSettle();
}

Future<void> chooseLanguage(WidgetTester tester, String option) async {
  await openLanguageDialog(tester);
  await tester.tap(find.byKey(Key('language-$option')));
  await tester.pumpAndSettle();
}

Future<String?> savedLanguage() async =>
    (await SharedPreferences.getInstance()).getString(LocaleProvider.prefsKey);
