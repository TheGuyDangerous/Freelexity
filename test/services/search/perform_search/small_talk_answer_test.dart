import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/replying_provider.dart';
import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;
  late ReplyingProvider model;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SearchServiceSetup();
    model = ReplyingProvider('Hello! What would you like to know?');
    setup.summarizer = Summarizer(createProvider: (_) async => model);
  });

  Future<Map<String, dynamic>> ask(WidgetTester tester, String text) async {
    final context = await openSearchCaller(tester);
    final answer = await tester.runAsync(
      () => setup.build().performSearch(context, text),
    );
    return answer!;
  }

  testWidgets('a greeting is answered without Google', (tester) async {
    final answer = await ask(tester, 'hii');

    expect(answer['summary'], 'Hello! What would you like to know?');
    expect(answer['searchResults'], isEmpty);
    expect(answer['model'], 'Test');
    expect(model.user, 'hii');
    expect(model.system, contains('Freelexity'));
    expect(setup.provider.queries, isEmpty);
  });

  testWidgets('a simple sum needs neither Google nor a model', (tester) async {
    final answer = await ask(tester, '12 * 7');

    expect(answer['summary'], '12 × 7 = 84');
    expect(model.user, isNull);
    expect(setup.provider.queries, isEmpty);
  });
}
