import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/toast_texts.dart';
import '../../../helpers/search/fake_internet.dart';
import '../../../helpers/search/json_replies.dart';
import '../../../helpers/search/search_caller_page.dart';

void main() {
  late List<MethodCall> toasts;

  setUp(() {
    chooseLocalModel();
    toasts = mockToastChannel();
  });

  testWidgets('summarizes with the local server and no Groq key', (
    tester,
  ) async {
    final internet = FakeInternet();
    final context = await openSearchCaller(tester);

    final result = await internet.search(tester, context);

    expect(result, isNotNull);
    expect(result!['summary'], 'Summary from the local model.');
    expect(result['query'], 'what is dart');
    expect(
      internet.requests.where((r) => r.url.host == 'api.groq.com'),
      isEmpty,
    );
    final body = sentJson(internet.chatRequests.single);
    final messages = body['messages'] as List<dynamic>;
    final prompt = (messages.last as Map<String, dynamic>)['content'] as String;
    expect(prompt, contains('Query: what is dart'));
    expect(prompt, contains('Text of one.example'));
    expect(prompt, contains('Text of two.example'));
    expect(toastTexts(toasts), isEmpty);
  });

  testWidgets('a page that does not load is replaced by its description', (
    tester,
  ) async {
    final internet = FakeInternet(pageStatus: 503);
    final context = await openSearchCaller(tester);

    final result = await internet.search(tester, context);

    final results = result!['searchResults'] as List<Map<String, dynamic>>;
    expect(results.first['scrapedContent'], isEmpty);
    expect(results.first['description'], 'About one.');
    expect(internet.chatRequests.single.body, contains('About one.'));
    expect(internet.chatRequests.single.body, isNot(contains('503')));
  });

  testWidgets('a repeated search reuses the cached summary', (tester) async {
    final internet = FakeInternet();
    final context = await openSearchCaller(tester);

    await internet.search(tester, context);
    final again = await internet.search(tester, context);

    expect(again!['summary'], 'Summary from the local model.');
    expect(internet.chatRequests, hasLength(1));
  });
}
