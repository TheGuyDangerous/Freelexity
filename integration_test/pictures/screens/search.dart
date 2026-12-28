import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/bar/photo_search_button.dart';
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
  question.clear();
  FocusManager.instance.primaryFocus?.unfocus();
  await stage.rest();
}

Future<void> showSearchBoxes(Stage stage) async {
  await stage.open(const SearchBoxes());
  await stage.picture('search_boxes');
}
