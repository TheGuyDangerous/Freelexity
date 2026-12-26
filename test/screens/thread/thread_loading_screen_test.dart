import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  Future<void> open(WidgetTester tester, Locale locale,
      {String? savedThreadPath}) async {
    await tester.pumpWidget(localizedApp(
      locale: locale,
      home: const Text('home'),
    ));
    unawaited(Navigator.of(tester.element(find.text('home')))
        .push(MaterialPageRoute<void>(
      builder: (_) => ThreadLoadingScreen(
        query: 'jaguar',
        savedThreadPath: savedThreadPath,
      ),
    )));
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
    testWidgets('says it is searching in ${locale.languageCode}',
        (tester) async {
      final strings = stringsFor(locale.languageCode);
      // As the first page, so its title is on screen from the first frame.
      await tester.pumpWidget(localizedApp(
        locale: locale,
        home: const ThreadLoadingScreen(query: 'jaguar'),
      ));

      expect(find.text(strings.threadSearching), findsOneWidget);
      expect(find.text('Searching...'), findsNothing);
      await finish(tester);
    });
  }

  testWidgets('without API keys it says why in the app language and closes',
      (tester) async {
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

  group('a saved thread', () {
    /// Writes [contents] to a thread file and returns its path.
    Future<String> threadFile(WidgetTester tester, String contents) async {
      final dir = (await tester
          .runAsync(() => Directory.systemTemp.createTemp('loading_test')))!;
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/thread.json');
      await tester.runAsync(() => file.writeAsString(contents));
      return file.path;
    }

    Future<void> openSaved(WidgetTester tester,
        {String? path, Map<String, dynamic>? data}) async {
      mockTtsChannel();
      await tester.pumpWidget(ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: localizedApp(
          locale: const Locale('en'),
          home: ThreadLoadingScreen(
            query: 'jaguar',
            savedThreadPath: path,
            savedThreadData: data,
          ),
        ),
      ));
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
          tester, () => find.byType(ThreadScreen).evaluate().isNotEmpty);
      await tester.pumpAndSettle();

      expectThread(tester);
    });

    testWidgets('opens from the data it is given', (tester) async {
      await openSaved(tester, data: thread);
      await tester.pumpAndSettle();

      expectThread(tester);
    });

    testWidgets('searches again when its file is not a JSON object',
        (tester) async {
      final path = await threadFile(tester, jsonEncode([thread]));
      await openSaved(tester, path: path);

      await pumpUntil(tester, () => toasts().isNotEmpty);
      await finish(tester);

      expect(find.byType(ThreadScreen), findsNothing);
      expect(toasts(), [stringsFor('en').searchMissingApiKey('Brave Search')]);
    });
  });
}
