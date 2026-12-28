import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/widgets/common/glass/glass_back_button.dart';
import 'package:freelexity/widgets/common/glass/glass_icon_button.dart';
import 'package:freelexity/widgets/settings/common/settings_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/glass/fake_alert.dart';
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
    final alert = FakeAlert(answer: 0);
    await pumpSettings(tester);

    expect(glass.look('button', 2)['label'], 'More info');
    await glass.change('button', null, 2);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(alert.look['title'], 'Image Search');
    expect(alert.titles, ['Close']);
  });

  testWidgets('has a back button only on a page of its own', (tester) async {
    await pumpSettings(tester);
    final navigator = Navigator.of(tester.element(find.byType(SettingsScreen)));
    expect(find.byType(GlassBackButton), findsNothing);

    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GlassBackButton, skipOffstage: false), findsOneWidget);

    tester
        .widget<GlassIconButton>(
          find.descendant(
            of: find.byType(GlassBackButton),
            matching: find.byType(GlassIconButton),
          ),
        )
        .onPressed!();
    await tester.pumpAndSettle();
    expect(find.byType(GlassBackButton), findsNothing);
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
