import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/app/pump.dart';
import '../../helpers/app/route_recorder.dart';
import '../../helpers/library/library_page.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('searches again for an item without a saved thread', (
    tester,
  ) async {
    mockToastChannel();
    final routes = RouteRecorder();
    await pumpLibrary(tester, routes: routes);

    await tester.tap(find.text('Newest search'));
    await tester.pump();

    final pages = routes.pages;
    expect(pages, [isA<ThreadLoadingScreen>()]);
    expect((pages.single as ThreadLoadingScreen).query, 'Newest search');
    expect((pages.single as ThreadLoadingScreen).savedThreadPath, isNull);

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('offers to search again when the saved thread file is gone', (
    tester,
  ) async {
    mockToastChannel();
    mockDocumentsFolder('/missing');
    final routes = RouteRecorder();
    await pumpLibrary(tester, routes: routes);

    await tester.tap(find.text('Saved jaguar'));
    final searchAgain = find.text('Search again');
    await pumpUntil(tester, () => searchAgain.evaluate().isNotEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(routes.pushed, isEmpty);

    await tester.tap(searchAgain);
    await tester.pump();
    final pages = routes.pages;
    expect(pages, [isA<ThreadLoadingScreen>()]);
    expect((pages.single as ThreadLoadingScreen).query, 'Saved jaguar');

    await tester.pump(const Duration(seconds: 5));
  });
}
