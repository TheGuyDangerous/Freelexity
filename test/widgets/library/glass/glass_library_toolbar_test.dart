import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/library/empty_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/library/glass_library_page.dart';
import '../../../helpers/library/library_page.dart';

void main() {
  testWidgets('the search field takes the place of title and buttons', (
    tester,
  ) async {
    final page = GlassLibraryPage();
    await page.open(tester);
    expect(find.text('Library'), findsOneWidget);

    await page.press(tester, [0, null]);
    expect(find.text('Library'), findsNothing);
    await tester.enterText(find.byType(TextField), 'jaguar');
    await tester.pump();
    expect(find.text('Saved jaguar'), findsOneWidget);
    expect(find.text('Newest search'), findsNothing);

    await page.glass.change('button', null, 1);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Newest search'), findsOneWidget);
  });

  testWidgets('the menu shows the statistics', (tester) async {
    final page = GlassLibraryPage(alert: 0);
    await page.open(tester);

    await page.press(tester, [1, 0]);

    expect(page.textOf('title'), 'Library Statistics');
    expect(
      page.textOf('text'),
      'Total Items: 3\nSaved Threads: 1\nHistory Items: 2',
    );
  });

  testWidgets('the library is cleared only after a yes', (tester) async {
    final page = GlassLibraryPage(alert: 0);
    await page.open(tester);
    await page.press(tester, [1, 3]);

    expect(page.textOf('title'), 'Clear all history?');
    expect(await storedQueries('saved_threads'), ['Saved jaguar']);
  });

  testWidgets('a yes clears the library', (tester) async {
    final page = GlassLibraryPage(alert: 1);
    await page.open(tester);
    await page.press(tester, [1, 3]);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(await storedQueries('saved_threads'), isEmpty);
  });
}
