import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/skeleton/skeleton_line.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/photo/image_query.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  testWidgets('another question can be asked while the rest is written', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'enableImageSearch': false,
    });
    mockTtsChannel();
    final service = FakeSearchService();
    final reply = Completer<http.Response>();

    await http.runWithClient(() async {
      await pumpFollowUpThread(
        tester,
        service,
        sections: [
          {'query': 'jaguar', 'summary': 'Big cats. …'},
        ],
      );
      await tester.tap(find.text('Continue'));
      await settleThread(tester);
      expect(inSection('jaguar', 'Continue'), findsNothing);
      expect(find.byType(SkeletonLine), findsNWidgets(2));

      await tester.enterText(find.byType(TextField), 'puma');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settleThread(tester);
      expect(service.queries, ['puma']);

      reply.complete(modelAnswer('They swim.'));
      await settleThread(tester);
      expect(inSection('jaguar', 'Big cats. They swim.'), findsOneWidget);
      service.answer('puma');
      await settleThread(tester);
      expect(inSection('puma', 'Answer to puma'), findsOneWidget);
    }, () => MockClient((_) => reply.future));
    await closeThread(tester);
  });
}
