import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_search_service.dart';
import '../../helpers/l10n.dart';
import '../../helpers/plugin_mocks.dart';
import '../../helpers/pump.dart';

void main() {
  late List<MethodCall> toastCalls;

  setUp(() {
    // No API keys: the search stops before it reaches the network.
    SharedPreferences.setMockInitialValues({});
    toastCalls = mockToastChannel();
  });
  tearDown(() => L10n.current = L10n.fallback);

  List<Object?> toasts() => toastCalls
      .where((call) => call.method == 'showToast')
      .map((call) => (call.arguments as Map)['msg'])
      .toList();

  /// Opens the loading screen over a home page and shows its first frame.
  Future<void> open(
    WidgetTester tester,
    Locale locale, {
    String? savedThreadPath,
  }) async {
    await tester.pumpWidget(
      localizedApp(locale: locale, home: const Text('home')),
    );
    unawaited(
      Navigator.of(tester.element(find.text('home'))).push(
        MaterialPageRoute<void>(
          builder: (_) => ThreadLoadingScreen(
            query: 'jaguar',
            savedThreadPath: savedThreadPath,
          ),
        ),
      ),
    );
    // The new route is offstage for its first frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// Lets the screen finish and the toast's timer run out.
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
  }

  for (final locale in translatedLocales) {
    testWidgets('says it is searching in ${locale.languageCode}', (
      tester,
    ) async {
      final strings = stringsFor(locale.languageCode);
      // As the first page, so its title is on screen from the first frame.
      await tester.pumpWidget(
        localizedApp(
          locale: locale,
          home: const ThreadLoadingScreen(query: 'jaguar'),
        ),
      );

      expect(find.text(strings.threadSearching), findsOneWidget);
      expect(find.text('Searching...'), findsNothing);
      await finish(tester);
    });
  }

  testWidgets('without API keys it says why in the app language and closes', (
    tester,
  ) async {
    await open(tester, const Locale('es'));
    await finish(tester);

    expect(find.text('home'), findsOneWidget);
    expect(toasts(), [stringsFor('es').searchMissingApiKey('Brave Search')]);
  });

  testWidgets('names a saved thread while it opens', (tester) async {
    await open(tester, const Locale('fr'), savedThreadPath: '/missing.json');

    expect(find.text('Ouverture du fil enregistré'), findsOneWidget);
    // Looking for the file is real I/O, which fake time never finishes.
    await tester.pumpWidget(const SizedBox());
  });

  group('progress', () {
    late FakeSearchService service;

    setUp(() => service = FakeSearchService());

    Future<void> search(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      await tester.pumpWidget(
        localizedApp(
          locale: locale,
          home: ThreadLoadingScreen(
            query: 'jaguar',
            searchService: service,
            slowAfter: const Duration(seconds: 12),
          ),
        ),
      );
      await pumpUntil(tester, () => service.queries.isNotEmpty);
      await tester.pump();
    }

    Text stage(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('searchStage')));

    testWidgets('names each step of the search', (tester) async {
      await search(tester);
      expect(stage(tester).data, 'Searching Brave...');
      expect(find.byKey(const Key('googleSlowSearchHint')), findsNothing);

      service.onStage!(SearchStage.reading);
      await tester.pump();
      expect(stage(tester).data, 'Reading the top pages...');

      service.onStage!(SearchStage.summarizing);
      await tester.pump();
      expect(stage(tester).data, 'Writing the answer...');

      service.fail('jaguar');
      await finish(tester);
    });

    testWidgets('says that Google takes a little longer', (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      await search(tester, locale: const Locale('fr'));

      expect(stage(tester).data, 'Recherche sur Google...');
      expect(find.text(stringsFor('fr').threadGoogleSlowHint), findsOneWidget);

      service.onStage!(SearchStage.reading);
      await tester.pump();
      expect(
        find.byKey(const Key('googleSlowSearchHint')),
        findsNothing,
        reason: 'Google is done once the pages are read',
      );

      service.fail('jaguar');
      await finish(tester);
    });

    testWidgets('says when a search takes a while', (tester) async {
      await search(tester);
      expect(find.byKey(const Key('slowSearchHint')), findsNothing);

      await tester.pump(const Duration(seconds: 13));

      expect(find.text(stringsFor('en').threadTakingLong), findsOneWidget);
      service.fail('jaguar');
      await finish(tester);
    });

    testWidgets('shows no search steps while a saved thread opens', (
      tester,
    ) async {
      await open(tester, const Locale('en'), savedThreadPath: '/missing.json');

      expect(find.byKey(const Key('searchStage')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('a saved thread', () {
    /// Writes [contents] to a thread file and returns its path.
    Future<String> threadFile(WidgetTester tester, String contents) async {
      final dir = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('loading_test'),
      ))!;
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/thread.json');
      await tester.runAsync(() => file.writeAsString(contents));
      return file.path;
    }

    Future<void> openSaved(
      WidgetTester tester, {
      String? path,
      Map<String, dynamic>? data,
    }) async {
      mockTtsChannel();
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
          child: localizedApp(
            locale: const Locale('en'),
            home: ThreadLoadingScreen(
              query: 'jaguar',
              savedThreadPath: path,
              savedThreadData: data,
            ),
          ),
        ),
      );
    }

    const thread = {
      'query': 'jaguar',
      'summary': 'Jaguars are big cats.',
      'searchResults': [
        {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
      ],
      'sections': [
        {'query': 'jaguar', 'summary': 'Jaguars are big cats.'},
      ],
    };

    void expectThread(WidgetTester tester) {
      final screen = tester.widget<ThreadScreen>(find.byType(ThreadScreen));
      expect(screen.query, 'jaguar');
      expect(screen.summary, 'Jaguars are big cats.');
      expect(screen.searchResults, thread['searchResults']);
      expect(screen.savedSections, thread['sections']);
    }

    testWidgets('opens from its file', (tester) async {
      final path = await threadFile(tester, jsonEncode(thread));
      await openSaved(tester, path: path);

      await pumpUntil(
        tester,
        () => find.byType(ThreadScreen).evaluate().isNotEmpty,
      );
      await tester.pumpAndSettle();

      expectThread(tester);
    });

    testWidgets('opens from the data it is given', (tester) async {
      await openSaved(tester, data: thread);
      await tester.pumpAndSettle();

      expectThread(tester);
    });

    testWidgets('searches again when its file is not a JSON object', (
      tester,
    ) async {
      final path = await threadFile(tester, jsonEncode([thread]));
      await openSaved(tester, path: path);

      await pumpUntil(tester, () => toasts().isNotEmpty);
      await finish(tester);

      expect(find.byType(ThreadScreen), findsNothing);
      expect(toasts(), [stringsFor('en').searchMissingApiKey('Brave Search')]);
    });

    testWidgets('does not search when it was closed while its file loads', (
      tester,
    ) async {
      final path = await threadFile(tester, 'broken');
      await openSaved(tester, path: path);
      await tester.pumpWidget(const SizedBox());

      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }

      expect(toasts(), isEmpty);
    });
  });
}
