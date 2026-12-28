import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/question/question_box.dart';
import 'package:freelexity/widgets/thread/thread_app_bar.dart';
import 'package:freelexity/widgets/thread/thread_section_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/glass/fake_glass.dart';
import '../../helpers/llm/chosen_model.dart';
import '../../helpers/thread/fake_search_service.dart';
import '../../helpers/thread/follow_up_thread.dart';
import '../../helpers/thread/live_thread.dart';

void main() {
  late FakeSearchService service;

  Future<void> openLongThread(WidgetTester tester) async {
    FakeGlass();
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'enableImageSearch': false,
    });
    mockTtsChannel();
    service = FakeSearchService();
    await pumpFollowUpThread(
      tester,
      service,
      sections: [
        {'query': 'jaguar', 'summary': 'Cats.\n\n' * 60},
      ],
    );
    tester.view.physicalSize = const Size(430, 900);
    await tester.pump();
  }

  testWidgets('the text runs below the title bar and the box', (tester) async {
    await openLongThread(tester);

    final list = tester.getRect(find.byType(ThreadSectionList));
    expect(list, const Rect.fromLTWH(0, 0, 430, 900));
    expect(
      tester.getTopLeft(sectionOf('jaguar')).dy,
      greaterThanOrEqualTo(tester.getRect(find.byType(ThreadAppBar)).bottom),
    );

    await tester.drag(find.text('Cats.').first, const Offset(0, -9000));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(sectionOf('jaguar')).bottom,
      lessThan(tester.getRect(find.byType(QuestionBox)).top),
    );
  });

  testWidgets('a long question fits above the keyboard in landscape', (
    tester,
  ) async {
    await openLongThread(tester);
    tester.view
      ..physicalSize = const Size(844, 390)
      ..viewInsets = const FakeViewPadding(bottom: 272);
    await tester.enterText(find.byType(TextField), 'puma ' * 200);
    await tester.pump();

    final box = tester.getRect(find.byType(QuestionBox));
    expect(tester.takeException(), isNull);
    expect(box.top, greaterThanOrEqualTo(0));
    expect(box.bottom, lessThanOrEqualTo(390 - 272));
  });

  testWidgets('a new question stops below the title bar', (tester) async {
    await openLongThread(tester);

    await tester.enterText(find.byType(TextField), 'puma');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await settleThread(tester);

    expect(service.queries, ['puma']);
    expect(
      tester.getTopLeft(sectionOf('puma')).dy,
      closeTo(tester.getRect(find.byType(ThreadAppBar)).bottom, 1),
    );
    await closeThread(tester);
  });
}
