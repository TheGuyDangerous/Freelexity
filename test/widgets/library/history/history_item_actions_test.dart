import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/library/history_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('reports the tapped item', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.text('MIT ranking'));

    expect(state.tapped, [historyItem]);
  });

  testWidgets('deletes an item with its trash button', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.widgetWithIcon(IconButton, Iconsax.trash).last);
    await tester.pump();

    expect(state.deleted, [1]);
    expect(find.text('MIT ranking'), findsNothing);
  });

  testWidgets('deletes an item swiped to the left', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.drag(find.text('Saved jaguar thread'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(state.deleted, [0]);
    expect(find.text('Saved jaguar thread'), findsNothing);
    expect(find.text('MIT ranking'), findsOneWidget);
  });

  testWidgets('does not delete an item swiped to the right', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.drag(find.text('Saved jaguar thread'), const Offset(600, 0));
    await tester.pumpAndSettle();

    expect(state.deleted, isEmpty);
    expect(find.text('Saved jaguar thread'), findsOneWidget);
  });

  testWidgets('Clear All History calls onClearAll', (tester) async {
    final state = await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.text('Clear All History'));

    expect(state.clearAllCount, 1);
  });
}
