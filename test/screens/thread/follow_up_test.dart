// Follow-up questions in a thread: each answer belongs to its own question,
// also when requests fail or finish late.
import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/thread/thread_section_widget.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_search_service.dart';
import '../../helpers/l10n.dart';
import '../../helpers/plugin_mocks.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({'enableImageSearch': false});
    service = FakeSearchService();
    mockTtsChannel();
  });

  Future<void> pumpThread(
    WidgetTester tester, {
    List<String> related = const [],
    List<dynamic>? sections,
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(430, 2000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: localizedApp(
          locale: locale,
          home: ThreadScreen(
            query: 'jaguar',
            summary: 'Answer to jaguar',
            searchResults: const [],
            searchService: service,
            savedSections:
                sections ??
                [
                  {
                    'query': 'jaguar',
                    'summary': 'Answer to jaguar',
                    'relatedQuestions': related,
                  },
                ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The section on screen for [query].
  Finder section(String query) => find.byWidgetPredicate(
    (widget) => widget is ThreadSectionWidget && widget.section.query == query,
  );

  Finder inSection(String query, String text) =>
      find.descendant(of: section(query), matching: find.text(text));

  testWidgets('a failed follow-up keeps the thread and can be tried again', (
    tester,
  ) async {
    await pumpThread(tester);
    await tester.enterText(find.byType(TextField), 'where do they live');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    service.fail('where do they live');
    await tester.pumpAndSettle();

    expect(find.byType(ThreadScreen), findsOneWidget);
    expect(find.text('Answer to jaguar'), findsOneWidget);
    // Another question can be asked.
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.text('Try again'), findsNothing);
    service.answer('where do they live');
    await tester.pumpAndSettle();

    expect(
      inSection('where do they live', 'Answer to where do they live'),
      findsOneWidget,
    );
    expect(section('where do they live'), findsOneWidget);
  });

  testWidgets('related questions wait until the running search is done', (
    tester,
  ) async {
    await pumpThread(tester, related: ['first', 'second']);

    await tester.tap(find.text('first'));
    await tester.pump();
    await tester.tap(find.text('second'));
    await tester.pump();
    expect(service.queries, ['first']);
    service.answer('first');
    await tester.pumpAndSettle();
    expect(inSection('first', 'Answer to first'), findsOneWidget);

    await tester.tap(find.text('second'));
    await tester.pump();
    service.answer('second');
    await tester.pumpAndSettle();
    expect(inSection('second', 'Answer to second'), findsOneWidget);
  });

  testWidgets('late related questions stay with the question they are for', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'enableImageSearch': false,
      'groqApiKey': 'key',
    });
    final replies = <Completer<http.Response>>[];
    final client = MockClient((_) {
      replies.add(Completer());
      return replies.last.future;
    });
    http.Response reply(String question) => http.Response(
      jsonEncode({
        'choices': [
          {
            'message': {'content': question},
          },
        ],
      }),
      200,
    );

    await http.runWithClient(() async {
      await pumpThread(tester, related: ['first', 'second']);
      for (final query in ['first', 'second']) {
        await tester.tap(find.text(query));
        await tester.pump();
        service.answer(query);
        await tester.pumpAndSettle();
      }
      replies[0].complete(reply('more about first'));
      replies[1].complete(reply('more about second'));
      await tester.pumpAndSettle();
    }, () => client);

    expect(inSection('first', 'more about first'), findsOneWidget);
    expect(inSection('second', 'more about second'), findsOneWidget);
    expect(find.text('more about first'), findsOneWidget);
  });

  testWidgets('late images stay with the question they are for', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpThread(tester, related: ['first', 'second']);
    for (final query in ['first', 'second']) {
      await tester.tap(find.text(query));
      await tester.pump();
      service.answer(query);
      await tester.pumpAndSettle();
    }
    List<String?>? images(String query) => tester
        .widget<ThreadSectionWidget>(section(query))
        .section
        .images
        ?.map((image) => image['url'])
        .toList();

    service.imageSearches[0].complete([
      {'url': 'https://example.com/first.png'},
    ]);
    await tester.pumpAndSettle();
    expect(images('first'), ['https://example.com/first.png']);
    expect(images('second'), isNull);

    service.imageSearches[1].complete([]);
    await tester.pumpAndSettle();
    expect(images('first'), ['https://example.com/first.png']);
    expect(images('second'), isEmpty);
  });

  testWidgets('a saved question without an answer can be tried again', (
    tester,
  ) async {
    await pumpThread(
      tester,
      sections: [
        {'query': 'jaguar', 'summary': 'Answer to jaguar'},
        {'query': 'puma', 'summary': null},
      ],
    );

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(service.queries, ['puma']);
  });

  testWidgets('says in the app language that a question failed', (
    tester,
  ) async {
    await pumpThread(
      tester,
      locale: const Locale('hi'),
      sections: [
        {'query': 'jaguar', 'summary': 'Answer to jaguar'},
        {'query': 'puma', 'summary': null},
      ],
    );

    expect(find.text('इस सवाल का जवाब नहीं मिल सका।'), findsOneWidget);
    expect(find.text('फिर से कोशिश करें'), findsOneWidget);
  });
}
