import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/glass/fake_glass.dart';
import '../../../helpers/settings/language_settings_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => L10n.current = L10n.fallback);

  testWidgets('the menu of iOS ticks the language and changes it', (
    tester,
  ) async {
    final glass = FakeGlass();
    final provider = await pumpLanguageTile(tester, chosen: const Locale('fr'));

    final look = glass.look('button');
    final items = (look['menu']! as List<Object?>)
        .cast<Map<Object?, Object?>>();
    expect(look['value'], 'Français');
    expect(items.first['title'], 'Langue du système');
    expect(
      items.where((item) => item['isSelected']! as bool).single['title'],
      'Français',
    );

    await glass.change('button', 0);
    await tester.pumpAndSettle();

    expect(provider.locale, isNull);
    expect(await savedLanguage(), isNull);
  });
}
