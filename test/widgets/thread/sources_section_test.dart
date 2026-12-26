import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/bouncy_scroll_behavior.dart';
import 'package:freelexity/widgets/thread/sources_section.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/l10n.dart';

/// Stands in for the url_launcher plugin and records what it was asked to open.
class FakeUrlLauncher extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  bool canLaunchResult = true;
  final checked = <String>[];
  final launched = <String>[];

  @override
  Future<bool> canLaunch(String url) async {
    checked.add(url);
    return canLaunchResult;
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

final results = <Map<String, dynamic>>[
  {
    'title': '  Jaguar \n\n facts\t',
    'url': 'https://en.wikipedia.org/wiki/Jaguar',
    'scrapedContent': 'The jaguar is\n\na large cat.',
  },
  {'title': 'Jaguar Cars', 'url': 'https://www.jaguar.com/models'},
  {'title': 'Jacksonville Jaguars', 'url': 'https://www.jaguars.com'},
];

Widget sources(List<Map<String, dynamic>> searchResults) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: SourcesSection(searchResults: searchResults),
      ),
    ),
  );
}

List<String> networkImageUrls(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => (image.image as NetworkImage).url)
      .toList();
}

void main() {
  late UrlLauncherPlatform realLauncher;
  late FakeUrlLauncher launcher;

  setUp(() {
    realLauncher = UrlLauncherPlatform.instance;
    launcher = FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
  });

  tearDown(() => UrlLauncherPlatform.instance = realLauncher);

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
      // Two favicons in the header plus one per visible source card.
      expect(networkImageUrls(tester).length, greaterThanOrEqualTo(4));

      await tester.tap(find.text('Sources'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
      expect(find.text('Jaguar Cars'), findsNothing);
    },
  );

  testWidgets('shows a source\'s details with tidied text in a bottom sheet', (
    tester,
  ) async {
    await tester.pumpWidget(sources(results));
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('en.wikipedia.org'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Jaguar facts')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('The jaguar is a large cat.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('en.wikipedia.org')),
      findsOneWidget,
    );
    expect(find.text('Visit Website'), findsOneWidget);
  });

  testWidgets('opens the source in the browser from the details sheet', (
    tester,
  ) async {
    await tester.pumpWidget(sources(results));
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('www.jaguar.com'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Visit Website'));
    await tester.pump();

    expect(launcher.checked, ['https://www.jaguar.com/models']);
    expect(launcher.launched, ['https://www.jaguar.com/models']);
  });

  testWidgets('does not try to open a URL no app can handle', (tester) async {
    launcher.canLaunchResult = false;
    await tester.pumpWidget(sources(results));
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('www.jaguar.com'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Visit Website'));
    await tester.pump();

    expect(launcher.checked, hasLength(1));
    expect(launcher.launched, isEmpty);
  });

  testWidgets('uses "No Title" for a source without a title', (tester) async {
    await tester.pumpWidget(
      sources([
        {'url': 'https://example.com/page'},
      ]),
    );
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('example.com'));
    await tester.pumpAndSettle();

    expect(find.text('No Title'), findsOneWidget);
  });

  test('BouncyScrollBehavior always bounces', () {
    final physics = BouncyScrollBehavior().getScrollPhysics(_FakeContext());

    expect(physics, isA<BouncingScrollPhysics>());
  });

  testWidgets('shows the sources and the details sheet in Spanish', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('es'),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: SourcesSection(
              searchResults: [
                {'url': 'https://example.com/page'},
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('Fuentes'), findsOneWidget);

    await tester.tap(find.text('Fuentes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('example.com'));
    await tester.pumpAndSettle();

    expect(find.text('Sin título'), findsOneWidget);
    expect(find.text('Visitar sitio web'), findsOneWidget);
  });

  testWidgets('keeps page titles and text in other scripts and accents', (
    tester,
  ) async {
    await tester.pumpWidget(
      sources([
        {
          'title': 'भारत का  इतिहास\u200B',
          'url': 'https://hi.wikipedia.org/wiki/x',
          'scrapedContent': 'Les élèves\u0007 étudient.',
        },
      ]),
    );
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('hi.wikipedia.org'));
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('भारत का इतिहास')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Les élèves étudient.')),
      findsOneWidget,
    );
  });

  for (final (name, stored) in [
    // Without a description from the search provider either.
    ('now', ''),
    ('in older saved threads', 'Failed to load page: 403'),
  ]) {
    testWidgets(
      'says in the app language when a page could not be read, as stored $name',
      (tester) async {
        usePhoneSize(tester);
        await tester.pumpWidget(
          localizedApp(
            locale: const Locale('fr'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: SourcesSection(
                  searchResults: [
                    {
                      'title': 'Le jaguar',
                      'url': 'https://example.com/page',
                      'scrapedContent': stored,
                    },
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Sources'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('example.com'));
        await tester.pumpAndSettle();

        final sheet = find.byType(BottomSheet);
        expect(
          find.descendant(
            of: sheet,
            matching: find.text(
              'Impossible de charger le texte de cette page.',
            ),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Failed to load page'), findsNothing);
      },
    );
  }
}

class _FakeContext extends Fake implements BuildContext {}
