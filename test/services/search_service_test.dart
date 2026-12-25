import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';

const _toastChannel = MethodChannel('PonnamKarthik/fluttertoast');

/// Answers Brave search, the result pages and a local LLM server, and
/// records every request, so a search runs end to end without a network.
class _FakeInternet {
  _FakeInternet({
    this.chatStatus = 200,
    this.braveStatus = 200,
    this.pageStatus = 200,
    this.braveResults = const [
      {
        'title': 'One',
        'url': 'https://one.example/a',
        'description': 'About <strong>one</strong>.',
      },
      {'title': 'Two', 'url': 'https://two.example/b'},
    ],
  });

  final int chatStatus;
  final int braveStatus;
  final int pageStatus;
  final List<Map<String, dynamic>> braveResults;
  final List<http.Request> requests = [];

  Iterable<http.Request> get chatRequests =>
      requests.where((r) => r.url.path == '/v1/chat/completions');

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final url = request.url;
    if (url.host == 'api.search.brave.com') {
      if (braveStatus != 200) return http.Response('', braveStatus);
      return http.Response(
        jsonEncode({
          'web': {'results': braveResults},
        }),
        200,
      );
    }
    if (url.host == '192.168.1.5') {
      if (chatStatus != 200) {
        return http.Response(
            jsonEncode({'error': 'model "llama3.2:1b" not found'}), chatStatus);
      }
      return http.Response(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'Summary from the local model.'}
            }
          ],
        }),
        200,
      );
    }
    return http.Response(
        '<html><body><main><p>Text of ${url.host}</p></main></body></html>',
        pageStatus);
  });
}

/// The text of the last message in a chat completion [request].
String _lastMessage(http.Request request) {
  final body = jsonDecode(request.body) as Map<String, dynamic>;
  final messages = body['messages'] as List<dynamic>;
  return (messages.last as Map<String, dynamic>)['content'] as String;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<String> toasts;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'braveApiKey': 'brave-key',
      LlmSettingsStore.providerKey: 'localServer',
      LlmSettingsStore.serverEndpointKey: 'http://192.168.1.5:11434',
      LlmSettingsStore.serverModelKey: 'llama3.2:1b',
    });
    toasts = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_toastChannel, (call) async {
      if (call.method == 'showToast') {
        toasts.add((call.arguments as Map)['msg'] as String);
      }
      return true;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_toastChannel, null);
  });

  /// Shows a loading page over a home page, as ThreadLoadingScreen does,
  /// and returns its context.
  Future<BuildContext> pumpLoadingPage(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Text('home')));
    unawaited(Navigator.of(tester.element(find.text('home'))).push(
      MaterialPageRoute<void>(builder: (_) => const Text('loading')),
    ));
    await tester.pumpAndSettle();
    return tester.element(find.text('loading'));
  }

  Future<Map<String, dynamic>?> search(
    WidgetTester tester,
    BuildContext context,
    _FakeInternet internet,
  ) {
    return tester.runAsync<Map<String, dynamic>?>(() => http.runWithClient(
          () => SearchService().performSearch(context, 'what is dart'),
          () => internet.client,
        ));
  }

  testWidgets('summarizes with the local server and no Groq key',
      (tester) async {
    final internet = _FakeInternet();
    final context = await pumpLoadingPage(tester);

    final result = await search(tester, context, internet);

    expect(result, isNotNull);
    expect(result!['summary'], 'Summary from the local model.');
    expect(result['query'], 'what is dart');
    expect(
        internet.requests.where((r) => r.url.host == 'api.groq.com'), isEmpty);
    final prompt = _lastMessage(internet.chatRequests.single);
    expect(prompt, contains('Query: what is dart'));
    expect(prompt, contains('Text of one.example'));
    expect(prompt, contains('Text of two.example'));
    expect(toasts, isEmpty);
  });

  testWidgets('keeps a result without a URL but reads only the others',
      (tester) async {
    final internet = _FakeInternet(braveResults: [
      {'title': 'No link'},
      {'title': 'Two', 'url': 'https://two.example/b'},
    ]);
    final context = await pumpLoadingPage(tester);

    final result = await search(tester, context, internet);

    final results = result!['searchResults'] as List<Map<String, dynamic>>;
    expect(results.map((r) => r['title']), ['No link', 'Two']);
    expect(results.first.containsKey('scrapedContent'), isFalse);
    expect(results.last['scrapedContent'], 'Text of two.example');
    expect(_lastMessage(internet.chatRequests.single),
        contains('Text of two.example'));
  });

  testWidgets('a page that does not load is replaced by its description',
      (tester) async {
    final internet = _FakeInternet(pageStatus: 503);
    final context = await pumpLoadingPage(tester);

    final result = await search(tester, context, internet);

    final results = result!['searchResults'] as List<Map<String, dynamic>>;
    expect(results.first['scrapedContent'], 'About one.');
    expect(internet.chatRequests.single.body, contains('About one.'));
    expect(internet.chatRequests.single.body, isNot(contains('503')));
  });

  testWidgets('a repeated search reuses the cached summary', (tester) async {
    final internet = _FakeInternet();
    final context = await pumpLoadingPage(tester);

    await search(tester, context, internet);
    final again = await search(tester, context, internet);

    expect(again!['summary'], 'Summary from the local model.');
    expect(internet.chatRequests, hasLength(1));
  });

  testWidgets('shows the summarizer error and leaves the screens to the caller',
      (tester) async {
    final internet = _FakeInternet(chatStatus: 404);
    final context = await pumpLoadingPage(tester);

    final result = await search(tester, context, internet);
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(toasts.single, contains('model "llama3.2:1b" not found'));
    expect(find.text('loading'), findsOneWidget);
  });

  testWidgets('asks for API keys in the app language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final strings = useLocale('hi');
    final context = await pumpLoadingPage(tester);

    final result = await search(tester, context, _FakeInternet());

    expect(result, isNull);
    expect(toasts, [strings.searchNeedsApiKeys]);
    expect(toasts.single, contains('API कुंजियाँ'));
  });

  testWidgets('reports a failed Brave search in the app language',
      (tester) async {
    final strings = useLocale('fr');
    final internet = _FakeInternet(braveStatus: 500);
    final context = await pumpLoadingPage(tester);

    final result = await search(tester, context, internet);
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(toasts, [strings.searchFailed]);
    expect(find.text('loading'), findsOneWidget);
  });

  group('getBasicSearchResults', () {
    Future<List<Map<String, dynamic>>> basicResults(http.Client client) {
      return http.runWithClient(
        () => SearchService().getBasicSearchResults('what is dart'),
        () => client,
      );
    }

    test('returns the Brave web results as they are', () async {
      final results = await basicResults(_FakeInternet().client);

      expect(results, [
        {
          'title': 'One',
          'url': 'https://one.example/a',
          'description': 'About <strong>one</strong>.',
        },
        {'title': 'Two', 'url': 'https://two.example/b'},
      ]);
    });

    test('returns nothing when Brave sends no web results', () async {
      for (final body in [
        '{"type": "search"}',
        '{"web": {"type": "search"}}',
        '{"web": {"results": [{"title": "One"}, "Two"]}}',
        '[]',
        'not json',
      ]) {
        final results = await basicResults(
            MockClient((_) async => http.Response(body, 200)));

        expect(results, isEmpty, reason: body);
      }
    });

    test('returns nothing when the Brave search fails', () async {
      final results =
          await basicResults(_FakeInternet(braveStatus: 500).client);

      expect(results, isEmpty);
    });
  });
}
