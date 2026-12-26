import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/bouncy_scroll_behavior.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thread/sources_page.dart';

class FakeContext extends Fake implements BuildContext {}

List<String> networkImageUrls(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => (image.image as NetworkImage).url)
      .toList();
}

void main() {
  testWidgets('starts collapsed with favicons for the first two sources', (
    tester,
  ) async {
    await tester.pumpWidget(sources(results));

    expect(find.text('Sources'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    expect(find.text('Jaguar Cars'), findsNothing);
    expect(networkImageUrls(tester), [
      'https://www.google.com/s2/favicons?domain=en.wikipedia.org&sz=64',
      'https://www.google.com/s2/favicons?domain=www.jaguar.com&sz=64',
    ]);
  });

  testWidgets(
    'expands to list every source with its host, and collapses again',
    (tester) async {
      await tester.pumpWidget(sources(results));

      await tester.tap(find.text('Sources'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_drop_up), findsOneWidget);
      expect(find.text('Jaguar Cars'), findsOneWidget);
      expect(find.text('www.jaguar.com'), findsOneWidget);
      expect(find.text('en.wikipedia.org'), findsOneWidget);
      expect(networkImageUrls(tester).length, greaterThanOrEqualTo(4));

      await tester.tap(find.text('Sources'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
      expect(find.text('Jaguar Cars'), findsNothing);
    },
  );

  test('BouncyScrollBehavior always bounces', () {
    final physics = BouncyScrollBehavior().getScrollPhysics(FakeContext());

    expect(physics, isA<BouncingScrollPhysics>());
  });
}
