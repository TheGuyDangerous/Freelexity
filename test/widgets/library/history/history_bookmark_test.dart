import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/library/history_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the bookmark button says whether the item is saved', (
    tester,
  ) async {
    await pumpHistory(tester, [savedItem, historyItem]);

    await tester.tap(find.widgetWithIcon(IconButton, Iconsax.bookmark_2));
    await tester.pump();
    expect(find.text('Removed from saved items'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(Harness)))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();

    final historyCard = find.ancestor(
      of: find.text('MIT ranking'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(
        of: historyCard,
        matching: find.widgetWithIcon(IconButton, Iconsax.bookmark),
      ),
    );
    await tester.pump();
    expect(find.text('Added to saved items'), findsOneWidget);
  });
}
