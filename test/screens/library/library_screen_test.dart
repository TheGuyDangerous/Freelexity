import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/screens/library/library_screen_state.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/library/empty_state.dart';
import 'package:freelexity/widgets/library/history_list.dart';
import 'package:freelexity/widgets/library/incognito_message.dart';
import 'package:freelexity/widgets/library/offline_label.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../../helpers/l10n.dart';
import '../../helpers/plugin_mocks.dart';
import '../../helpers/pump.dart';

String entry(String query, String timestamp, {String? path}) {
  return jsonEncode({
    'query': query,
    'summary': 'Summary of $query',
    'timestamp': timestamp,
    'path': ?path,
  });
}

/// Records the routes pushed on top of the library.
class RouteRecorder extends NavigatorObserver {
  final pushed = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) pushed.add(route);
  }

  /// The pages built by the pushed routes.
  List<Widget> pages(WidgetTester tester) {
    final context = tester.element(find.byType(LibraryScreen));
    return pushed
        .map((route) => (route as MaterialPageRoute).builder(context))
        .toList();
  }
}

Future<void> pumpLibrary(
  WidgetTester tester, {
  RouteRecorder? routes,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        builder: L10n.sync,
        home: const LibraryScreen(),
        navigatorObservers: [?routes],
      ),
    ),
  );
  // Let the screen and ThemeProvider finish reading preferences.
  await tester.pump();
}

/// The queries shown in the history list, top to bottom.
List<String> shownQueries(WidgetTester tester) {
  final list = tester.widget<HistoryList>(find.byType(HistoryList));
  return list.searchHistory.map((item) => item['query'] as String).toList();
}

Future<List<String>> storedQueries(String key) async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(key) ?? [])
      .map(
        (item) => (jsonDecode(item) as Map<String, dynamic>)['query'] as String,
      )
      .toList();
}

void main() {
  const savedTimestamp = '2024-12-10T10:00:00.000';

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'saved_threads': [
        entry('Saved jaguar', savedTimestamp, path: '/missing/thread.json'),
      ],
      'search_history': [
        entry('Older search', '2024-12-01T08:00:00.000'),
        'not json',
        entry('Newest search', '2024-12-11T08:00:00.000'),
        // The same search as the saved thread; only the saved one is shown.
        entry('Saved jaguar', savedTimestamp),
      ],
    });
  });

  group('loading', () {
    testWidgets('merges saved threads and history, newest first', (
      tester,
    ) async {
      await pumpLibrary(tester);

      expect(find.text('Library'), findsOneWidget);
      expect(shownQueries(tester), [
        'Newest search',
        'Saved jaguar',
        'Older search',
      ]);
      expect(find.byType(OfflineLabel), findsOneWidget);
      final saved = tester
          .widget<HistoryList>(find.byType(HistoryList))
          .searchHistory
          .firstWhere((item) => item['query'] == 'Saved jaguar');
      expect(saved['isSaved'], isTrue);
    });

    testWidgets('shows the empty state when there is no history', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await pumpLibrary(tester);

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.byType(HistoryList), findsNothing);
    });

    testWidgets('hides history in incognito mode', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('incognitoMode', true);
      await pumpLibrary(tester);

      expect(find.byType(IncognitoMessage), findsOneWidget);
      expect(find.text('Newest search'), findsNothing);
    });
  });

  group('searching', () {
    testWidgets('filters by query, ignoring case, and resets on close', (
      tester,
    ) async {
      await pumpLibrary(tester);

      await tester.tap(find.byIcon(Iconsax.search_normal));
      await tester.pump();
      expect(find.text('Library'), findsNothing);
      expect(find.text('Search saved arguments...'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'SEARCH');
      await tester.pump();
      expect(shownQueries(tester), ['Newest search', 'Older search']);

      await tester.enterText(find.byType(TextField), 'nothing like this');
      await tester.pump();
      expect(find.byType(EmptyState), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      expect(shownQueries(tester), hasLength(3));

      await tester.enterText(find.byType(TextField), 'jaguar');
      await tester.pump();
      await tester.tap(find.byIcon(Iconsax.close_circle));
      await tester.pump();

      expect(find.text('Library'), findsOneWidget);
      expect(shownQueries(tester), [
        'Newest search',
        'Saved jaguar',
        'Older search',
      ]);
    });
  });

  group('deleting', () {
    testWidgets('removes an item and saves the rest', (tester) async {
      await pumpLibrary(tester);

      final olderCard = find.ancestor(
        of: find.text('Older search'),
        matching: find.byType(Card),
      );
      await tester.tap(
        find.descendant(
          of: olderCard,
          matching: find.widgetWithIcon(IconButton, Iconsax.trash),
        ),
      );
      await tester.pump();

      expect(shownQueries(tester), ['Newest search', 'Saved jaguar']);
      expect(await storedQueries('search_history'), ['Newest search']);
      expect(await storedQueries('saved_threads'), ['Saved jaguar']);
    });

    testWidgets('removes the right item while the list is filtered', (
      tester,
    ) async {
      await pumpLibrary(tester);
      await tester.tap(find.byIcon(Iconsax.search_normal));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'jaguar');
      await tester.pump();

      await tester.tap(find.widgetWithIcon(IconButton, Iconsax.trash));
      await tester.pump();

      expect(await storedQueries('saved_threads'), isEmpty);
      expect(await storedQueries('search_history'), [
        'Newest search',
        'Older search',
      ]);
    });

    testWidgets('keeps at most 50 items when saving', (tester) async {
      SharedPreferences.setMockInitialValues({
        'search_history': [
          for (var i = 0; i < 52; i++)
            entry(
              'Search $i',
              DateTime(2024, 1, 1).add(Duration(hours: i)).toIso8601String(),
            ),
        ],
      });
      await pumpLibrary(tester);

      // The newest search is shown first.
      await tester.tap(find.widgetWithIcon(IconButton, Iconsax.trash).first);
      await tester.pump();

      final stored = await storedQueries('search_history');
      expect(stored, hasLength(maxHistoryItems));
      expect(stored.first, 'Search 50');
      expect(stored, isNot(contains('Search 51')));
      expect(stored, isNot(contains('Search 0')));
    });

    testWidgets('keeps an answer the assistant saved while the app was in the '
        'background', (tester) async {
      await pumpLibrary(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.runAsync(
        () => SharedPreferencesStorePlatform.instance.setValue(
          'StringList',
          'flutter.search_history',
          [
            entry('Asked the assistant', '2024-12-12T08:00:00.000'),
            entry('Older search', '2024-12-01T08:00:00.000'),
            entry('Newest search', '2024-12-11T08:00:00.000'),
          ],
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();

      expect(shownQueries(tester).first, 'Asked the assistant');

      final newestCard = find.ancestor(
        of: find.text('Newest search'),
        matching: find.byType(Card),
      );
      await tester.tap(
        find.descendant(
          of: newestCard,
          matching: find.widgetWithIcon(IconButton, Iconsax.trash),
        ),
      );
      await tester.pump();

      expect(await storedQueries('search_history'), [
        'Asked the assistant',
        'Older search',
      ]);
    });

    testWidgets('Clear All History empties the library and storage', (
      tester,
    ) async {
      await pumpLibrary(tester);

      await tester.tap(find.text('Clear All History'));
      await tester.pump();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(await storedQueries('saved_threads'), isEmpty);
      expect(await storedQueries('search_history'), isEmpty);
    });
  });

  group('toolbar', () {
    testWidgets('the statistics sheet counts saved and history items', (
      tester,
    ) async {
      await pumpLibrary(tester);

      await tester.tap(find.byIcon(Iconsax.chart));
      await tester.pumpAndSettle();

      expect(find.text('Library Statistics'), findsOneWidget);
      String valueOf(String label) {
        final row = find
            .ancestor(of: find.text(label), matching: find.byType(Row))
            .first;
        return tester
            .widgetList<Text>(
              find.descendant(of: row, matching: find.byType(Text)),
            )
            .last
            .data!;
      }

      expect(valueOf('Total Items'), '3');
      expect(valueOf('Saved Threads'), '1');
      expect(valueOf('History Items'), '2');
    });

    testWidgets('filter and export say they are coming soon', (tester) async {
      await pumpLibrary(tester);

      await tester.tap(find.byIcon(Iconsax.filter));
      await tester.pump();
      expect(find.text('Filter options coming soon'), findsOneWidget);

      ScaffoldMessenger.of(tester.element(find.byType(LibraryScreen)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Iconsax.export_1));
      await tester.pump();
      expect(find.text('Export/Import options coming soon'), findsOneWidget);
    });
  });

  group('opening an item', () {
    // Without API keys the loading screen gives up at once and closes again,
    // so the tests look at the routes that were pushed rather than the screen.

    /// Waits for the tap to push a route. Reading the saved thread is real
    /// file I/O: each step needs real time to complete and a pump to resume
    /// the code waiting on it.
    Future<void> waitForPush(WidgetTester tester, RouteRecorder routes) async {
      for (var i = 0; i < 50 && routes.pushed.isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
    }

    /// Lets the toast that [ThreadLoadingScreen] shows time out.
    Future<void> letToastExpire(WidgetTester tester) =>
        tester.pump(const Duration(seconds: 5));

    testWidgets('searches again for an item without a saved thread', (
      tester,
    ) async {
      mockToastChannel();
      final routes = RouteRecorder();
      await pumpLibrary(tester, routes: routes);

      await tester.tap(find.text('Newest search'));
      await tester.pump();

      final pages = routes.pages(tester);
      expect(pages, [isA<ThreadLoadingScreen>()]);
      expect((pages.single as ThreadLoadingScreen).query, 'Newest search');
      expect((pages.single as ThreadLoadingScreen).savedThreadPath, isNull);

      await letToastExpire(tester);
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
      final pages = routes.pages(tester);
      expect(pages, [isA<ThreadLoadingScreen>()]);
      expect((pages.single as ThreadLoadingScreen).query, 'Saved jaguar');

      await letToastExpire(tester);
    });

    testWidgets('opens a saved thread from its file', (tester) async {
      mockTtsChannel();
      final dir = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('library_test'),
      ))!;
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/thread.json');
      await tester.runAsync(
        () => file.writeAsString(
          jsonEncode({
            'query': 'Saved jaguar',
            'summary': 'Jaguars are the largest cats in the Americas.',
            'searchResults': [
              {
                'title': 'Jaguar',
                'url': 'https://en.wikipedia.org/wiki/Jaguar',
              },
            ],
          }),
        ),
      );
      SharedPreferences.setMockInitialValues({
        'saved_threads': [
          entry('Saved jaguar', savedTimestamp, path: file.path),
        ],
      });
      final routes = RouteRecorder();
      await pumpLibrary(tester, routes: routes);

      await tester.tap(find.text('Saved jaguar'));
      await waitForPush(tester, routes);

      final pages = routes.pages(tester);
      expect(pages, [isA<ThreadScreen>()]);
      final thread = pages.single as ThreadScreen;
      expect(thread.query, 'Saved jaguar');
      expect(thread.summary, 'Jaguars are the largest cats in the Americas.');
      expect(
        thread.searchResults.single['url'],
        'https://en.wikipedia.org/wiki/Jaguar',
      );
      expect(thread.savedSections, isNull);

      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('opens a thread saved before iOS moved the app folder', (
      tester,
    ) async {
      mockTtsChannel();
      final dir = Directory.systemTemp.createTempSync('library_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      mockDocumentsFolder(dir.path);
      File('${dir.path}/thread_1.json').writeAsStringSync(
        jsonEncode({
          'query': 'Saved jaguar',
          'summary': 'Jaguars are big cats.',
          'searchResults': <Object>[],
        }),
      );

      // A full path from an older version of the app, and just the name.
      for (final path in [
        '/Application/OLD-UUID/Documents/thread_1.json',
        'thread_1.json',
      ]) {
        SharedPreferences.setMockInitialValues({
          'saved_threads': [entry('Saved jaguar', savedTimestamp, path: path)],
        });
        final routes = RouteRecorder();
        await tester.pumpWidget(const SizedBox());
        await pumpLibrary(tester, routes: routes);
        await tester.tap(find.text('Saved jaguar'));
        await waitForPush(tester, routes);

        expect(routes.pages(tester), [isA<ThreadScreen>()], reason: path);
        await tester.pump(const Duration(seconds: 1));
      }
    });
  });

  group('saved thread files', () {
    /// Writes [contents] to a thread file that a saved library item points
    /// to, and returns the path.
    Future<String> saveThreadFile(WidgetTester tester, String contents) async {
      final dir = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('library_test'),
      ))!;
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/thread.json');
      await tester.runAsync(() => file.writeAsString(contents));
      SharedPreferences.setMockInitialValues({
        'saved_threads': [
          entry('Saved jaguar', savedTimestamp, path: file.path),
        ],
      });
      return file.path;
    }

    Future<List<Widget>> openSavedJaguar(WidgetTester tester) async {
      final routes = RouteRecorder();
      await pumpLibrary(tester, routes: routes);
      await tester.tap(find.text('Saved jaguar'));
      for (var i = 0; i < 50 && routes.pushed.isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      return routes.pages(tester);
    }

    testWidgets('opens every section of a saved thread', (tester) async {
      mockTtsChannel();
      final sections = [
        {
          'query': 'Saved jaguar',
          'summary': 'Jaguars are big cats.',
          'searchResults': [
            {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
          ],
          'relatedQuestions': ['How fast is a jaguar?'],
          'images': [
            {
              'url': 'https://img.example/jaguar.jpg',
              'websiteName': 'img.example',
              'favicon': null,
            },
          ],
        },
        {'query': 'How fast is a jaguar?', 'summary': 'About 80 km/h.'},
      ];
      await saveThreadFile(
        tester,
        jsonEncode({
          'query': 'Saved jaguar',
          'summary': 'Jaguars are big cats.',
          'searchResults': [
            {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
          ],
          'sections': sections,
        }),
      );

      final pages = await openSavedJaguar(tester);

      final thread = pages.single as ThreadScreen;
      expect(thread.query, 'Saved jaguar');
      expect(thread.savedSections, sections);
      expect(thread.savedSections, isA<List<Map<String, dynamic>>>());

      await tester.pump(const Duration(seconds: 1));
    });

    for (final (name, contents) in [
      ('not JSON', 'not json'),
      ('not a JSON object', '["Saved jaguar"]'),
      ('missing its answer', '{"query": "Saved jaguar", "searchResults": []}'),
      (
        'of the wrong shape',
        '{"query": "Saved jaguar", "summary": "Big cats.", "searchResults": {}}',
      ),
    ]) {
      testWidgets(
        'offers to search again when the saved thread file is $name',
        (tester) async {
          await saveThreadFile(tester, contents);
          final routes = RouteRecorder();
          await pumpLibrary(tester, routes: routes);

          await tester.tap(find.text('Saved jaguar'));
          await pumpUntil(
            tester,
            () => find.text('Search again').evaluate().isNotEmpty,
          );

          expect(routes.pushed, isEmpty);
          expect(
            find.text(stringsFor('en').librarySavedThreadFailed),
            findsOneWidget,
          );
          await tester.pump(const Duration(seconds: 5));
        },
      );
    }
  });

  group('in other languages', () {
    for (final locale in translatedLocales) {
      testWidgets('shows the history in ${locale.languageCode}', (
        tester,
      ) async {
        usePhoneSize(tester);
        final strings = stringsFor(locale.languageCode);
        await pumpLibrary(tester, locale: locale);

        expect(find.text(strings.libraryTitle), findsOneWidget);
        expect(find.text(strings.libraryClearAll), findsOneWidget);
        expect(find.text(strings.libraryOffline), findsOneWidget);
        expect(find.text('Clear All History'), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('shows the empty library in ${locale.languageCode}', (
        tester,
      ) async {
        usePhoneSize(tester);
        SharedPreferences.setMockInitialValues({});
        final strings = stringsFor(locale.languageCode);
        await pumpLibrary(tester, locale: locale);

        expect(find.text(strings.libraryEmptyTitle), findsOneWidget);
        expect(find.text(strings.libraryEmptyBody), findsOneWidget);
        expect(find.text(strings.libraryStartSearching), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('explains incognito mode in ${locale.languageCode}', (
        tester,
      ) async {
        usePhoneSize(tester);
        SharedPreferences.setMockInitialValues({'incognitoMode': true});
        final strings = stringsFor(locale.languageCode);
        await pumpLibrary(tester, locale: locale);

        expect(find.text(strings.libraryIncognitoTitle), findsOneWidget);
        expect(find.text(strings.libraryIncognitoHint), findsOneWidget);
        expect(find.text(strings.libraryGoToSettings), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the statistics sheet counts in French', (tester) async {
      await pumpLibrary(tester, locale: const Locale('fr'));

      await tester.tap(find.byIcon(Iconsax.chart));
      await tester.pumpAndSettle();

      expect(find.text('Statistiques de la bibliothèque'), findsOneWidget);
      expect(find.text('Éléments au total'), findsOneWidget);
      expect(find.text('Fils enregistrés'), findsOneWidget);
      expect(find.text("Recherches dans l'historique"), findsOneWidget);
    });

    testWidgets('dates the items in Spanish', (tester) async {
      await pumpLibrary(tester, locale: const Locale('es'));

      // 10 Dec 2024, long enough ago to show the date.
      expect(find.text('10 dic 2024'), findsOneWidget);
    });

    testWidgets('says the filter is coming soon in Hindi', (tester) async {
      await pumpLibrary(tester, locale: const Locale('hi'));

      await tester.tap(find.byIcon(Iconsax.filter));
      await tester.pump();

      expect(find.text('फ़िल्टर जल्द ही आएँगे'), findsOneWidget);
    });
  });
}
