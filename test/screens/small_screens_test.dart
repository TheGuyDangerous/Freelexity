// What does not fit on a small or sideways iPhone must be reachable by
// scrolling and stay clear of the Dynamic Island and the home indicator.
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/license/license_screen.dart';
import 'package:freelexity/screens/settings/summarization_settings_screen.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:freelexity/widgets/thread/image_section.dart';
import 'package:freelexity/widgets/thread/sources_section.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_phone.dart';
import '../helpers/fake_search_service.dart';

/// A screen in logical pixels with its safe area.
typedef Phone = ({String name, Size size, FakeViewPadding safeArea});

const Phone proMax = (
  name: 'iPhone 15 Pro Max',
  size: Size(430, 932),
  safeArea: FakeViewPadding(top: 59, bottom: 34),
);
const Phone landscape = (
  name: 'iPhone 15 Pro Max in landscape',
  size: Size(932, 430),
  safeArea: FakeViewPadding(left: 59, right: 59, bottom: 21),
);
const Phone small = (
  name: 'iPhone SE',
  size: Size(375, 667),
  safeArea: FakeViewPadding(top: 20),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void use(WidgetTester tester, Phone phone) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = phone.size
      ..padding = phone.safeArea
      ..viewPadding = phone.safeArea;
    addTearDown(tester.view.reset);
  }

  Rect safeRect(Phone phone) => Rect.fromLTRB(
    phone.safeArea.left,
    phone.safeArea.top,
    phone.size.width - phone.safeArea.right,
    phone.size.height - phone.safeArea.bottom,
  );

  void expectInside(WidgetTester tester, Finder finder, Rect area) {
    final rect = tester.getRect(finder);
    expect(rect.left, greaterThanOrEqualTo(area.left));
    expect(rect.top, greaterThanOrEqualTo(area.top));
    expect(rect.right, lessThanOrEqualTo(area.right));
    expect(rect.bottom, lessThanOrEqualTo(area.bottom));
  }

  Widget app(Widget home) => ChangeNotifierProvider(
    create: (_) => ThemeProvider(),
    child: MaterialApp(home: home),
  );

  for (final phone in [proMax, small, landscape]) {
    testWidgets('a source can be opened on an ${phone.name}', (tester) async {
      use(tester, phone);
      await tester.pumpWidget(
        app(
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
      expectInside(tester, button, safeRect(phone));
      expect(button.hitTestable(), findsOneWidget);
    });

    testWidgets('every meaning of a query can be chosen on an ${phone.name}', (
      tester,
    ) async {
      use(tester, phone);
      SharedPreferences.setMockInitialValues({'groqApiKey': 'key'});
      final service = FakeSearchService();
      await http.runWithClient(() async {
        await tester.pumpWidget(
          app(ThreadLoadingScreen(query: 'jaguar', searchService: service)),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }, () => _ambiguousJaguar);

      expect(find.text('Clarify Your Search'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final last = find.text('Continue with original search');
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expectInside(tester, last, safeRect(phone));
      await tester.tap(last);
      await tester.pump();
      expect(service.queries, ['jaguar']);
    });

    testWidgets('an empty library offers to search on an ${phone.name}', (
      tester,
    ) async {
      use(tester, phone);
      final fake = FakePhone(tester);
      await fake.openApp(screen: phone.size);
      await tester.tap(find.text('Library'));
      await fake.settle();
      // The wide test font makes the title too long for the smallest phone.
      tester.takeException();

      final button = find.widgetWithText(FilledButton, 'Start Searching');
      await tester.ensureVisible(button);
      await fake.settle();
      expect(button.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(button).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top),
      );
      await fake.closeApp();
    });
  }

  testWidgets('the search bar stays clear of the Dynamic Island', (
    tester,
  ) async {
    use(tester, landscape);
    final phone = FakePhone(tester);
    await phone.openApp(screen: landscape.size);

    expectInside(tester, find.byType(CustomSearchBar), safeRect(landscape));
    expect(tester.takeException(), isNull);
    await phone.closeApp();
  });

  for (final (name, screen) in [
    ('license', const LicenseScreen()),
    ('summarization', const SummarizationSettingsScreen()),
  ]) {
    testWidgets('the $name text stays clear of the Dynamic Island', (
      tester,
    ) async {
      use(tester, landscape);
      await tester.pumpWidget(app(screen));
      await tester.pumpAndSettle();

      final texts = find.descendant(
        of: find.byType(Scrollable).first,
        matching: find.byType(Text),
      );
      expect(texts, findsWidgets);
      for (final element in texts.evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.left, greaterThanOrEqualTo(landscape.safeArea.left));
        expect(
          rect.right,
          lessThanOrEqualTo(landscape.size.width - landscape.safeArea.right),
        );
      }
    });
  }

  testWidgets('a drag on the small images scrolls the page', (tester) async {
    for (final size in [proMax.size, landscape.size, const Size(1032, 1376)]) {
      use(tester, (name: '', size: size, safeArea: FakeViewPadding.zero));
      final page = ScrollController();
      await tester.pumpWidget(
        app(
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

      // All four are inside the section, whatever the width.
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

/// Groq calls the query ambiguous and has five meanings for it.
final _ambiguousJaguar = MockClient((request) async {
  final wantsOptions = request.body.contains('You are a Disambiguation Agent');
  return http.Response(
    jsonEncode({
      'choices': [
        {
          'message': {
            'content': jsonEncode(
              wantsOptions
                  ? [
                      for (var i = 1; i <= 5; i++)
                        {
                          'displayText':
                              'Meaning $i of the word jaguar, with a '
                              'title of about two lines',
                          'description': 'A longer description of it. ' * 4,
                        },
                    ]
                  : {
                      'isAmbiguous': true,
                      'confidenceScore': 1.0,
                      'ambiguityType': 'homonym',
                    },
            ),
          },
        },
      ],
    }),
    200,
  );
});
