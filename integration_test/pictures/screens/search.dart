import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/bar/photo_search_button.dart';
import 'package:freelexity/widgets/common/question/question_box.dart';
import 'package:material_ui/material_ui.dart';

import '../stage.dart';
import 'search_boxes.dart';

Future<void> showPhotoMenu(Stage stage) async {
  final button = stage.tester.getCenter(find.byType(PhotoSearchButton));
  await stage.touch('tap', button);
  await stage.rest();
  await stage.picture('photo_menu');
  await stage.touch('tap', const Offset(60, 140));
  await stage.rest();
}

Future<void> showTypedQuestion(Stage stage) async {
  await stage.tap(find.byType(TextField));
  final question = stage.tester
      .widget<TextField>(find.byType(TextField))
      .controller!;
  question.text = 'Who owns Antarctica, and who decides what happens there?';
  await stage.rest();
  await stage.picture('typed');
  final field = stage.tester.getRect(find.byType(TextField));
  await stage.touch('hold', field.topLeft + const Offset(60, 20), [1.0]);
  await stage.rest();
  await stage.picture('typed_held');
  final box = stage.tester.getRect(find.byType(QuestionBox));
  await stage.touch('tap', box.bottomRight - const Offset(30, 30));
  await stage.rest();
  await stage.picture('typed_sent');
  question.clear();
}

Future<void> showSearchBoxes(Stage stage) async {
  await stage.open(const SearchBoxes());
  await stage.picture('search_boxes');
}
