import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/assistant/assistant_settings_page.dart';
import '../../../helpers/glass/fake_glass.dart';

void main() {
  late FakeGlass glass;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    glass = FakeGlass();
  });

  testWidgets('a voice of the phone is picked from the menu', (tester) async {
    await AssistantSettingsPage().show(tester);
    expect(find.bySubtype<DropdownButton<Object?>>(), findsNothing);
    final look = glass.look('button', 2);
    final items = (look['menu']! as List<Object?>)
        .cast<Map<Object?, Object?>>();
    expect(look['value'], 'Default voice');
    expect(items.map((item) => item['title']), [
      'Default voice',
      'en-x-one',
      'en-x-two',
    ]);

    await glass.change('button', 2, 2);
    await tester.pumpAndSettle();

    expect((await savedAssistantSettings()).voiceName, 'en-x-two');
    expect(find.text('en-x-two'), findsOneWidget);

    await glass.change('button', 0, 2);
    await tester.pumpAndSettle();
    expect((await savedAssistantSettings()).voiceName, isNull);
  });

  testWidgets('a voice of ElevenLabs needs loaded voices', (tester) async {
    await AssistantSettingsPage().show(tester);

    await glass.change('segments', 1, 2);
    await tester.pumpAndSettle();

    expect(find.text('Load your voices, then pick one'), findsOneWidget);
  });
}
