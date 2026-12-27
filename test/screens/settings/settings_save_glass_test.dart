import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/glass/fake_glass.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('changes are saved with the glass button', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final glass = FakeGlass();
    await pumpSettings(tester);
    await tester.tap(find.text('Incognito Mode'));
    await tester.pumpAndSettle();
    expect(glass.look('surface')['radius'], isNull);
    expect(glass.look('button')['text'], 'Save');

    await glass.change('button', null);
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('incognitoMode'), isTrue);
    expect(find.text('You have unsaved changes'), findsNothing);
  });
}
