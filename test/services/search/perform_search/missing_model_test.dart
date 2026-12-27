import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

import '../../../helpers/search/fake_internet.dart';
import '../../../helpers/search/search_caller_page.dart';

void main() {
  setUp(chooseLocalModel);

  testWidgets('a missing model is reported in the words of the server', (
    tester,
  ) async {
    final internet = FakeInternet(chatStatus: 404);
    final context = await openSearchCaller(tester);

    await expectLater(
      internet.search(tester, context),
      throwsA(
        isA<SummarizationException>().having(
          (e) => e.message,
          'message',
          contains('model "llama3.2:1b" not found'),
        ),
      ),
    );
  });
}
