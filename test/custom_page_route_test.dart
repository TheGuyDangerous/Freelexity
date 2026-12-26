import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/custom_page_route.dart';

void main() {
  test('takes 300 ms to transition', () {
    final route = CustomPageRoute(child: const Text('Next page'));

    expect(route.transitionDuration, const Duration(milliseconds: 300));
  });

  testWidgets('fades the new page in over the transition', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const Text('First page')),
    );

    unawaited(
      navigatorKey.currentState!.push(
        CustomPageRoute(child: const Text('Next page')),
      ),
    );
    await tester.pump();

    double opacity() {
      // The first frame of a push is built offstage, so include offstage widgets.
      final fade = find.ancestor(
        of: find.text('Next page', skipOffstage: false),
        matching: find.byType(FadeTransition, skipOffstage: false),
      );
      return tester.widget<FadeTransition>(fade.first).opacity.value;
    }

    expect(opacity(), 0);

    await tester.pump(const Duration(milliseconds: 150));
    expect(opacity(), closeTo(0.5, 0.01));

    await tester.pump(const Duration(milliseconds: 150));
    expect(opacity(), 1);
    expect(find.text('Next page'), findsOneWidget);
  });

  testWidgets('fades the page out again when popped', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const Text('First page')),
    );
    unawaited(
      navigatorKey.currentState!.push(
        CustomPageRoute(child: const Text('Next page')),
      ),
    );
    await tester.pumpAndSettle();

    navigatorKey.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    final fade = find.ancestor(
      of: find.text('Next page'),
      matching: find.byType(FadeTransition),
    );
    expect(
      tester.widget<FadeTransition>(fade.first).opacity.value,
      closeTo(0.5, 0.01),
    );

    await tester.pumpAndSettle();
    expect(find.text('Next page'), findsNothing);
    expect(find.text('First page'), findsOneWidget);
  });
}
