import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/app/custom_page_route.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/search/search_start_page.dart';

void main() {
  testWidgets('stands still while another screen covers it', (tester) async {
    await pumpSearchStart(tester);
    final first = suggestionRows(tester).first;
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
    expect(first.offset, lessThan(covered + 10));
  });

  testWidgets('can be scrolled by hand when the phone reduces motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpSearchStart(tester);
    final first = suggestionRows(tester).first;

    await tester.pump(const Duration(seconds: 1));
    expect(first.offset, 0);

    await tester.drag(find.byType(ListView).first, const Offset(-200, 0));
    await tester.pump();
    expect(first.offset, greaterThan(100));
  });
}
