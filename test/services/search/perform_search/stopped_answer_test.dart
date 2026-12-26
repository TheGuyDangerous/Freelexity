import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/model_writer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  testWidgets('an answer a newer question stopped is not an error', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final setup = SearchServiceSetup()
      ..writer.failure = const AnswerStoppedException();
    final context = await openSearchCaller(tester);

    final answer = await tester.runAsync(
      () => setup.build().performSearch(context, 'flutter'),
    );

    expect(answer, isNull);
    expect(setup.errors, isEmpty);
  });
}
