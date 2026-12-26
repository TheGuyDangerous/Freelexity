import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/settings/language_settings_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => L10n.current = L10n.fallback);

  testWidgets('says the app follows the phone language by default', (
    tester,
  ) async {
    await pumpLanguageTile(tester);

    expect(find.text('App language'), findsOneWidget);
    expect(find.text('System default (English)'), findsOneWidget);
  });

  testWidgets('picking a language switches the app to it and saves it', (
    tester,
  ) async {
    final provider = await pumpLanguageTile(tester);

    await chooseLanguage(tester, 'es');

    expect(find.byType(AlertDialog), findsNothing);
    expect(provider.locale, const Locale('es'));
    expect(await savedLanguage(), 'es');
    expect(find.text('Idioma de la app'), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);
    expect(L10n.current.localeName, 'es');
  });

  testWidgets('picking the system default goes back to the phone language', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'hi'});
    final provider = await pumpLanguageTile(tester, chosen: const Locale('hi'));
    expect(find.text('ऐप की भाषा'), findsOneWidget);

    await chooseLanguage(tester, 'system');

    expect(provider.locale, isNull);
    expect(await savedLanguage(), isNull);
    expect(find.text('System default (English)'), findsOneWidget);
  });
}
