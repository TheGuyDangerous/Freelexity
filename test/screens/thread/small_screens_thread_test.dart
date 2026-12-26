import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/images/image_section.dart';
import 'package:freelexity/widgets/thread/sources/sources_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/small_phones.dart';
import '../../helpers/app/themed_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final phone in [proMax, small, landscape]) {
    testWidgets('a source can be opened on an ${phone.name}', (tester) async {
      usePhone(tester, phone);
      await tester.pumpWidget(
        themedApp(
          Scaffold(
            body: ListView(
              children: [
                SourcesSection(
                  searchResults: [
                    {
                      'title':
                          'A title that is long enough to need two lines ' * 2,
                      'url': 'https://example.com',
                      'scrapedContent': 'Some text of the page. ' * 40,
                    },
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sources'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('example.com'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final button = find.widgetWithText(FilledButton, 'Visit Website');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      expectInSafeArea(tester, button, phone);
      expect(button.hitTestable(), findsOneWidget);
    });
  }

  testWidgets('a drag on the small images scrolls the page', (tester) async {
    for (final size in [proMax.size, landscape.size, const Size(1032, 1376)]) {
      usePhone(tester, (name: '', size: size, safeArea: FakeViewPadding.zero));
      final page = ScrollController();
      await tester.pumpWidget(
        themedApp(
          Scaffold(
            body: ListView(
              key: UniqueKey(),
              controller: page,
              children: [
                ImageSection(
                  images: [
                    for (var i = 0; i < 5; i++)
                      {
                        'url': 'https://img.example/$i.jpg',
                        'websiteName': 'Site',
                      },
                  ],
                ),
                const SizedBox(height: 3000),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final section = tester.getRect(find.byType(ImageSection));
      final tiles = find.descendant(
        of: find.byType(GridView),
        matching: find.byType(ClipRRect),
      );
      expect(tiles, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        final tile = tester.getRect(tiles.at(i));
        expect(section.contains(tile.topLeft), isTrue);
        expect(tile.bottom, lessThanOrEqualTo(section.bottom));
      }

      await tester.drag(find.byType(GridView), const Offset(0, -100));
      await tester.pump();
      expect(page.offset, greaterThan(50));
    }
  });
}
