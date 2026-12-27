import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  testWidgets('a new question comes into view and stays while it is answered', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'enableImageSearch': false,
    });
    mockTtsChannel();
    final service = FakeSearchService();
    await pumpFollowUpThread(
      tester,
      service,
      sections: [
        {'query': 'jaguar', 'summary': 'Cats.\n\n' * 60},
      ],
    );
    tester.view.physicalSize = const Size(430, 900);
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'puma');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleThread(tester);
    final top = tester.getTopLeft(sectionOf('puma')).dy;
    expect(top, lessThan(100));

    for (var words = 10; words < 200; words += 40) {
      service.onDraft!(draft(summary: 'word ' * words));
      await settleThread(tester);
      expect(tester.getTopLeft(sectionOf('puma')).dy, top);
    }
    await closeThread(tester);
  });
}
