import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_controller.dart';
import 'package:freelexity/widgets/common/glass/glass_button_bar.dart';
import 'package:freelexity/widgets/home/home_tabs.dart';
import 'package:freelexity/widgets/library/glass/glass_history_row.dart';
import 'package:freelexity/widgets/library/library_layout.dart';
import 'package:material_ui/material_ui.dart';

import '../stage.dart';

final Finder _bar = find.byType(GlassButtonBar);
final Finder _list = find.byType(CustomScrollView);
final Finder _row = find.byType(GlassHistoryRow).at(1);

Future<void> showLibraryControls(Stage stage) async {
  await stage.showTab(HomeTabs.library);
  final bar = stage.tester.getRect(_bar);
  await stage.touch('tap', bar.centerRight - const Offset(25, 0));
  await stage.rest();
  await stage.picture('library_menu');
  await stage.touch('tap', bar.bottomCenter + const Offset(-20, 0));
  await stage.rest();
  await stage.picture('library_stats');
  await stage.answer(0);
  await stage.rest();
  await stage.touch('tap', bar.centerLeft + const Offset(25, 0));
  await stage.rest();
  stage.tester.widget<TextField>(find.byType(TextField)).onChanged!('jaguar');
  await stage.rest();
  await stage.picture('library_search');
  final field = stage.tester.getRect(find.byType(TextField));
  await stage.touch('tap', field.centerRight - const Offset(24, 0));
  await stage.rest();
  await stage.tester.drag(_list, const Offset(0, -190));
  await stage.rest();
  await stage.picture('library_scrolled');
  await stage.tester.drag(_list, const Offset(0, 190));
}

Future<void> showLibraryRows(Stage stage) async {
  await stage.showTab(HomeTabs.library);
  final row = stage.tester.getRect(_row);
  await stage.touch('hold', row.center, [1.0]);
  await stage.rest();
  await stage.picture('library_row_menu');
  await stage.touch('tap', const Offset(200, 90));
  await stage.rest();
  final swipe = stage.touch('drag', row.centerRight - const Offset(30, 0), [
    row.left + 180,
    row.center.dy,
    60,
  ]);
  await stage.rest(const Duration(seconds: 3));
  await stage.picture('library_swipe');
  await swipe;
  await stage.rest();
  await stage.touch('drag', row.centerRight - const Offset(30, 0), [
    row.left + 10,
    row.center.dy,
    900,
  ]);
  await stage.rest();
  await stage.picture('library_delete');
  await stage.answer(0);
  await stage.rest();
  await stage.picture('library_kept');
}

Future<void> showLibraryDelete(Stage stage) async {
  if (stage.look == 'large_text') return;
  await stage.showTab(HomeTabs.library);
  final row = stage.tester.getRect(_row);
  await stage.touch('hold', row.center, [1.0]);
  await stage.rest();
  await stage.touch('tap', row.bottomLeft + const Offset(168, 74));
  await stage.rest();
  await stage.picture('library_menu_delete');
  await stage.answer(1);
  await stage.rest();
  await stage.picture('library_deleted');
}

Future<void> showEmptyLibrary(Stage stage) async {
  await stage.open(
    LibraryLayout(
      controller: LibraryController(),
      onItemTap: (_) {},
      onSearch: (_) {},
    ),
  );
  await stage.picture('library_empty');
}
