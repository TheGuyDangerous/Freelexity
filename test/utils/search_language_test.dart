import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/search_language.dart';

import '../helpers/l10n/l10n.dart';

void main() {
  test('follows the language the app is shown in', () {
    expect(SearchLanguage.code(), 'en');
    expect(SearchLanguage.acceptLanguage(), 'en-US,en;q=0.9');

    useLocale('fr');
    expect(SearchLanguage.code(), 'fr');
    expect(SearchLanguage.acceptLanguage(), 'fr-FR,fr;q=0.9,en;q=0.8');
  });

  test('takes the strings it is given', () {
    expect(SearchLanguage.code(stringsFor('hi')), 'hi');
    expect(
      SearchLanguage.acceptLanguage(stringsFor('es')),
      'es-ES,es;q=0.9,en;q=0.8',
    );
  });
}
