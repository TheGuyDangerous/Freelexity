import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/common/question/question_box.dart';
import 'package:freelexity/widgets/thread/questions/send_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/writing_search.dart';
import '../sample_answer.dart';
import '../stage.dart';
import 'thread.dart';

Future<void> showWrittenAnswer(Stage stage) async {
  await stage.open(
    ThreadScreen(
      query: 'How fast can a jaguar run?',
      searchService: WritingSearch(),
    ),
  );
  await stage.rest(const Duration(seconds: 5));
  await stage.picture('writing');
  await stage.tester.drag(threadList.first, const Offset(0, -260));
  await stage.rest();
  await stage.picture('writing_scrolled');
}

Future<void> showFollowUp(Stage stage) async {
  await stage.open(
    ThreadScreen(
      query: 'How fast can a jaguar run?',
      savedSections: [sampleAnswer],
      searchService: WritingSearch(),
    ),
  );
  final box = stage.tester.getRect(find.byType(QuestionBox).last);
  await stage.touch('tap', box.center);
  await stage.rest();
  final field = find.byType(TextField).last;
  stage.tester.widget<TextField>(field).controller!.text =
      'And which of the big cats is the best swimmer over a long distance?';
  await stage.rest();
  await stage.picture('follow_up');
  await stage.touch(
    'tap',
    stage.tester.getCenter(find.byType(SendButton).last),
  );
  await stage.rest(const Duration(seconds: 3));
  await stage.picture('follow_up_sent');
}

Future<void> showFailedAnswer(Stage stage) async {
  await stage.open(
    ThreadScreen(
      query: 'How fast can a jaguar run?',
      savedSections: const [
        {'query': 'How fast can a jaguar run?'},
      ],
      searchService: WritingSearch(),
    ),
  );
  await stage.picture('failed');
}
