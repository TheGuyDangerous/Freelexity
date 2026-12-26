import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/library/empty_state.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/library/library_page.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('filters by query, ignoring case, and resets on close', (
    tester,
  ) async {
    await pumpLibrary(tester);

    await tester.tap(find.byIcon(Iconsax.search_normal));
    await tester.pump();
    expect(find.text('Library'), findsNothing);
    expect(find.text('Search saved arguments...'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'SEARCH');
    await tester.pump();
    expect(shownQueries(tester), ['Newest search', 'Older search']);

    await tester.enterText(find.byType(TextField), 'nothing like this');
    await tester.pump();
    expect(find.byType(EmptyState), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(shownQueries(tester), hasLength(3));

    await tester.enterText(find.byType(TextField), 'jaguar');
    await tester.pump();
    await tester.tap(find.byIcon(Iconsax.close_circle));
    await tester.pump();

    expect(find.text('Library'), findsOneWidget);
    expect(shownQueries(tester), [
      'Newest search',
      'Saved jaguar',
      'Older search',
    ]);
  });
}
