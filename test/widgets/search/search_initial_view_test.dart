import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/custom_page_route.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/widgets/search/grid_background.dart';
import 'package:freelexity/widgets/search/search_initial_view.dart';
import 'package:freelexity/widgets/search/sparkle_logo.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/plugin_mocks.dart';

/// Records the routes pushed on top of the first one.
class RouteRecorder extends NavigatorObserver {
  final pushed = <CustomPageRoute>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) pushed.add(route as CustomPageRoute);
  }
}

void main() {
  late RouteRecorder routes;

  setUp(() {
    routes = RouteRecorder();
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpView(WidgetTester tester, {Locale? locale}) {
    return tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        builder: L10n.sync,
        navigatorObservers: [routes],
        home: const Scaffold(body: SearchInitialView()),
      ),
    );
  }

  /// The scroll controllers of the two scrolling suggestion rows.
  List<ScrollController> rows(WidgetTester tester) {
    return tester
        .widgetList<ListView>(find.byType(ListView))
        .map((list) => list.controller!)
        .toList();
  }

  testWidgets('shows the logo, tagline, grid and suggestions', (tester) async {
    await pumpView(tester);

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
    expect(rows(tester), hasLength(2));
  });

  testWidgets('scrolls the first row left and the second row right', (
    tester,
  ) async {
    await pumpView(tester);
    final [first, second] = rows(tester);
    expect(first.offset, 0);

    // The rows move one pixel every 16 ms. The second row starts by jumping
    // to its far end and then moves back towards the start.
    await tester.pump(const Duration(milliseconds: 16));
    expect(first.offset, closeTo(1, 0.01));
    final secondStart = second.offset;
    expect(secondStart, greaterThan(1000));

    // At the same speed on every screen: 60 Hz and then 120 Hz.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 8));
    }
    expect(first.offset, closeTo(11, 0.01));
    expect(second.offset, closeTo(secondStart - 10, 0.01));
  });

  testWidgets('wraps a row around when it reaches the end', (tester) async {
    await pumpView(tester);
    final [first, second] = rows(tester);

    // Lay out the end of the first row so its scroll extent is exact.
    first.jumpTo(first.position.maxScrollExtent);
    await tester.pump();
    first.jumpTo(first.position.maxScrollExtent - 0.5);
    second.jumpTo(0.5);
    final secondEnd = second.position.maxScrollExtent;
    await tester.pump(const Duration(milliseconds: 16));

    expect(first.offset, 0);
    expect(second.offset, secondEnd);
  });

  testWidgets('searches for a tapped suggestion', (tester) async {
    mockToastChannel();
    await pumpView(tester);

    await tester.tap(find.text('Who owns Antarctica?').first);
    await tester.pump();

    expect(routes.pushed, hasLength(1));
    final route = routes.pushed.single;
    expect(route.transitionDuration, const Duration(milliseconds: 300));
    final page = route.child;
    expect(page, isA<ThreadLoadingScreen>());
    expect((page as ThreadLoadingScreen).query, 'Who owns Antarctica?');

    // Without API keys the loading screen closes again; let its toast expire.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('stands still while another screen covers it', (tester) async {
    await pumpView(tester);
    final first = rows(tester).first;
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.push(CustomPageRoute(child: const Text('answer'))));
    await tester.pumpAndSettle();
    final covered = first.offset;

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(first.offset, covered);
    expect(tester.binding.hasScheduledFrame, isFalse);

    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(first.offset, greaterThan(covered));
    // Without jumping ahead.
    expect(first.offset, lessThan(covered + 10));
  });

  testWidgets('can be scrolled by hand when the phone reduces motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpView(tester);
    final first = rows(tester).first;

    await tester.pump(const Duration(seconds: 1));
    expect(first.offset, 0);

    await tester.drag(find.byType(ListView).first, const Offset(-200, 0));
    await tester.pump();
    expect(first.offset, greaterThan(100));
  });

  for (final locale in translatedLocales) {
    testWidgets('shows the tagline and suggestions in ${locale.languageCode}', (
      tester,
    ) async {
      usePhoneSize(tester);
      final strings = stringsFor(locale.languageCode);
      await pumpView(tester, locale: locale);

      expect(find.text(strings.searchTagline), findsOneWidget);
      expect(find.text(strings.suggestionLoveHormone), findsWidgets);
      expect(find.text(strings.suggestionPagers), findsWidgets);
      expect(find.text(strings.suggestionOpenSource), findsOneWidget);
      expect(find.text('Where knowledge begins'), findsNothing);
      expect(find.text('What is love hormone?'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('searches for the suggestion in the language it is shown in', (
    tester,
  ) async {
    mockToastChannel();
    await pumpView(tester, locale: const Locale('es'));

    await tester.tap(find.text('¿Qué es la hormona del amor?').first);
    await tester.pump();

    final page = routes.pushed.single.pageBuilder(
      tester.element(find.byType(SearchInitialView)),
      kAlwaysCompleteAnimation,
      kAlwaysDismissedAnimation,
    );
    expect((page as ThreadLoadingScreen).query, '¿Qué es la hormona del amor?');

    await tester.pump(const Duration(seconds: 5));
  });
}
