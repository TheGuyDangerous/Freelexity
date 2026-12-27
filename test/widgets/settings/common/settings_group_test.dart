import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/common/settings_card.dart';
import 'package:freelexity/widgets/settings/common/settings_group.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/glass/fake_glass.dart';

void main() {
  Finder cards() => find.descendant(
    of: find.byType(SettingsCard),
    matching: find.byType(Material),
  );

  Future<void> show(WidgetTester tester) => tester.pumpWidget(
    const MaterialApp(
      home: Scaffold(
        body: SettingsGroup(
          children: [
            SettingsCard(child: Text('One')),
            SettingsCard(child: Text('Two')),
          ],
        ),
      ),
    ),
  );

  testWidgets('rows share one card with a line between them', (tester) async {
    FakeGlass();
    await show(tester);

    expect(cards(), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('every row has its own card without glass', (tester) async {
    await show(tester);

    expect(cards(), findsNWidgets(2));
    expect(find.byType(Divider), findsNothing);
  });
}
