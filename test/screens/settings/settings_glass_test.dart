import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/common/settings_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/glass/fake_glass.dart';
import '../../helpers/llm/fake_claude.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  late FakeGlass glass;
  setUp(() {
    SharedPreferences.setMockInitialValues({'incognitoMode': true});
    forgetClaudeKey();
    glass = FakeGlass();
  });

  testWidgets('every switch is the one of iOS', (tester) async {
    await pumpSettings(tester);

    expect(find.byType(Switch), findsNothing);
    expect(
      [for (var i = 0; i < 4; i++) glass.look('switch', i)['label']],
      [
        'Enable Image Search',
        'Incognito Mode',
        'Write the answer live',
        'Dark Mode',
      ],
    );
  });

  testWidgets('a change on the switch waits to be saved', (tester) async {
    await pumpSettings(tester);

    await glass.change('switch', false);
    await tester.pumpAndSettle();

    expect(find.text('You have unsaved changes'), findsOneWidget);
  });

  testWidgets('explains the image search', (tester) async {
    await pumpSettings(tester);

    expect(glass.look('button', 2)['label'], 'More info');
    await glass.change('button', null, 2);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('icons have the colour of the switches', (tester) async {
    await pumpSettings(tester);

    final icon = tester.widget<Container>(
      find.descendant(
        of: find.byType(SettingsIcon).first,
        matching: find.byType(Container),
      ),
    );
    final color = (icon.decoration! as BoxDecoration).color;
    expect(color?.toARGB32(), glass.look('switch')['tint']);
  });
}
