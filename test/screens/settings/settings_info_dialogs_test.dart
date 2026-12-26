import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('says in Hindi that images come from Google', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final strings = stringsFor('hi');
    await pumpSettings(tester, locale: const Locale('hi'));
    await openInfoOf(tester, strings.settingsImageSearch);

    expect(find.text(strings.settingsImageSearchDialogBody), findsOneWidget);
    await tester.tap(find.text('बंद करें'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
