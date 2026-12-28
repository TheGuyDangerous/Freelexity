import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  testWidgets('images do not wait for the first word', (tester) async {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    final service = FakeSearchService();
    await openLiveThread(tester, service);
    expect(service.imageSearches, isEmpty);

    service.onStage!(SearchStage.summarizing);
    await settleThread(tester);
    expect(service.imageSearches, hasLength(1));

    service.onDraft!(draft(sources: 2, summary: 'Jaguars are'));
    await settleThread(tester);
    expect(service.imageSearches, hasLength(1));
    await closeThread(tester);
  });
}
