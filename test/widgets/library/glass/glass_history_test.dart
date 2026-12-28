import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';

import '../../../helpers/library/glass_library_page.dart';
import '../../../helpers/library/library_page.dart';

void main() {
  final row = find.text('Older search');

  testWidgets('a swipe asks and brings the row back after a no', (
    tester,
  ) async {
    final page = GlassLibraryPage(alert: 0);
    await page.open(tester);

    await tester.drag(row, const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(page.textOf('title'), 'Delete from the library?');
    expect(page.textOf('text'), 'Older search');
    expect(row.hitTestable(), findsOneWidget);
  });

  testWidgets('a swipe deletes the row after a yes', (tester) async {
    final page = GlassLibraryPage(alert: 1);
    await page.open(tester);

    await tester.drag(row, const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(row, findsNothing);
    expect(await storedQueries('search_history'), ['Newest search']);
  });

  testWidgets('the menu of a row can delete it', (tester) async {
    final page = GlassLibraryPage(alert: 1, menu: 1);
    await page.open(tester);

    await tester.longPress(row);
    await tester.pumpAndSettle();

    expect(page.shown.map((call) => call.method), ['menu', 'alert']);
    expect(row, findsNothing);
  });

  testWidgets('the menu of a row can search again', (tester) async {
    final page = GlassLibraryPage(menu: 0);
    await page.open(tester);

    await tester.longPress(row);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final thread = tester.widget<ThreadScreen>(find.byType(ThreadScreen));
    expect(thread.query, 'Older search');
  });
}
