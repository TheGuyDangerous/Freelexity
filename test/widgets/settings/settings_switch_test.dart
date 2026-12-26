import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/settings_switch.dart';

void main() {
  Future<List<bool>> pumpSwitch(
    WidgetTester tester, {
    required bool value,
    Widget? trailing,
  }) async {
    final changes = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsSwitch(
            title: 'Incognito Mode',
            subtitle: 'Do not save search history',
            value: value,
            onChanged: changes.add,
            trailing: trailing,
          ),
        ),
      ),
    );
    return changes;
  }

  testWidgets('shows its title, subtitle and value', (tester) async {
    await pumpSwitch(tester, value: true);

    expect(find.text('Incognito Mode'), findsOneWidget);
    expect(find.text('Do not save search history'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });

  testWidgets('asks to turn on when off and to turn off when on', (
    tester,
  ) async {
    final turnOn = await pumpSwitch(tester, value: false);
    await tester.tap(find.byType(Switch));
    expect(turnOn, [true]);

    final turnOff = await pumpSwitch(tester, value: true);
    await tester.tap(find.text('Incognito Mode'));
    expect(turnOff, [false]);
  });

  testWidgets('sits on its own rounded Material so the tap ripple shows', (
    tester,
  ) async {
    await pumpSwitch(tester, value: false);

    // ListTile reports an error when a coloured box between it and the
    // nearest Material would hide its ink.
    final material = tester.widget<Material>(
      find
          .ancestor(
            of: find.byType(SwitchListTile),
            matching: find.byType(Material),
          )
          .first,
    );
    final theme = Theme.of(tester.element(find.byType(SwitchListTile)));
    expect(material.color, theme.colorScheme.surfaceContainerHighest);
    expect(material.borderRadius, BorderRadius.circular(12));
  });

  testWidgets('shows the trailing widget beside the text', (tester) async {
    await pumpSwitch(tester, value: false, trailing: const Icon(Icons.lock));

    expect(find.byIcon(Icons.lock), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).secondary,
      isA<Icon>(),
    );
  });
}
