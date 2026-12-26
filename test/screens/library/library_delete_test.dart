import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/history/library_store.dart';
import 'package:freelexity/widgets/library/empty_state.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/library/library_page.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('removes an item and saves the rest', (tester) async {
    await pumpLibrary(tester);

    final olderCard = find.ancestor(
      of: find.text('Older search'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(
        of: olderCard,
        matching: find.widgetWithIcon(IconButton, Iconsax.trash),
      ),
    );
    await tester.pump();

    expect(shownQueries(tester), ['Newest search', 'Saved jaguar']);
    expect(await storedQueries('search_history'), ['Newest search']);
    expect(await storedQueries('saved_threads'), ['Saved jaguar']);
  });

  testWidgets('removes the right item while the list is filtered', (
    tester,
  ) async {
    await pumpLibrary(tester);
    await tester.tap(find.byIcon(Iconsax.search_normal));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'jaguar');
    await tester.pump();

    await tester.tap(find.widgetWithIcon(IconButton, Iconsax.trash));
    await tester.pump();

    expect(await storedQueries('saved_threads'), isEmpty);
    expect(await storedQueries('search_history'), [
      'Newest search',
      'Older search',
    ]);
  });

  testWidgets('keeps at most 50 items when saving', (tester) async {
    SharedPreferences.setMockInitialValues({
      'search_history': [
        for (var i = 0; i < 52; i++)
          entry(
            'Search $i',
            DateTime(2024, 1, 1).add(Duration(hours: i)).toIso8601String(),
          ),
      ],
    });
    await pumpLibrary(tester);

    await tester.tap(find.widgetWithIcon(IconButton, Iconsax.trash).first);
    await tester.pump();

    final stored = await storedQueries('search_history');
    expect(stored, hasLength(LibraryStore.maxItems));
    expect(stored.first, 'Search 50');
    expect(stored, isNot(contains('Search 51')));
    expect(stored, isNot(contains('Search 0')));
  });

  testWidgets('Clear All History empties the library and storage', (
    tester,
  ) async {
    await pumpLibrary(tester);

    await tester.tap(find.text('Clear All History'));
    await tester.pump();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(await storedQueries('saved_threads'), isEmpty);
    expect(await storedQueries('search_history'), isEmpty);
  });
}
