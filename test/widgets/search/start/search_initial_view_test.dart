import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/app/custom_page_route.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/widgets/search/grid_background.dart';
import 'package:freelexity/widgets/search/sparkle_logo.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/route_recorder.dart';
import '../../../helpers/search/search_start_page.dart';

void main() {
  testWidgets('shows the logo, tagline, grid and suggestions', (tester) async {
    await pumpSearchStart(tester);

    expect(find.byType(SparkleLogo), findsOneWidget);
    expect(find.text('Where knowledge begins'), findsOneWidget);
    final grid = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<GridBackgroundPainter>()
        .single;
    expect(grid.gridSize, 100);
    expect(grid.opacity, 0.03);
    expect(find.text('What is love hormone?'), findsWidgets);
    expect(find.text('💝'), findsWidgets);
    expect(find.text('How did pagers work?'), findsWidgets);
    expect(find.text("What's open source?"), findsOneWidget);
    expect(suggestionRows(tester), hasLength(2));
  });

  testWidgets('searches for a tapped suggestion', (tester) async {
    final routes = RouteRecorder();
    mockToastChannel();
    await pumpSearchStart(tester, routes: routes);

    await tester.tap(find.text('Who owns Antarctica?').first);
    await tester.pump();

    expect(routes.pushed, hasLength(1));
    final route = routes.pushed.single as CustomPageRoute;
    expect(route.transitionDuration, const Duration(milliseconds: 300));
    final page = route.child;
    expect(page, isA<ThreadLoadingScreen>());
    expect((page as ThreadLoadingScreen).query, 'Who owns Antarctica?');

    await tester.pump(const Duration(seconds: 5));
  });
}
