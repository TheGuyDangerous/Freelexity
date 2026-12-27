import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/home/home_navigation_bar.dart';
import 'package:freelexity/widgets/home/home_tabs.dart';
import 'package:material_ui/material_ui.dart';

import '../stage.dart';
import 'thread.dart';

Offset _tab(Stage stage, int index) =>
    stage.tester.getRect(find.byType(HomeNavigationBar)).topCenter +
    Offset(95.0 * (index - 1), 30);

Future<void> showTouchedTabs(Stage stage) async {
  await stage.touch('tap', _tab(stage, HomeTabs.settings));
  await stage.rest();
  await stage.picture('tabs_tapped');
  final end = _tab(stage, HomeTabs.search);
  final drag = stage.touch('drag', _tab(stage, HomeTabs.settings), [
    end.dx,
    end.dy,
    40,
  ]);
  for (var i = 1; i <= 4; i++) {
    await stage.rest(const Duration(milliseconds: 900));
    await stage.picture('tabs_dragged_$i');
  }
  await drag;
  await stage.rest();
  await stage.picture('tabs_dropped');
}

Future<void> showTabEnds(Stage stage) async {
  await stage.showTab(HomeTabs.library);
  await stage.picture('library');
  final history = find.byType(ListView);
  await stage.tester.drag(history, const Offset(0, -3000));
  await stage.rest();
  await stage.picture('library_end');
  await stage.showTab(HomeTabs.settings);
  final settings = find.byType(SingleChildScrollView).last;
  await stage.tester.drag(settings, const Offset(0, -250));
  await stage.rest();
  await stage.picture('settings_middle');
  await stage.tester.drag(settings, const Offset(0, -3000));
  await stage.rest();
  await stage.picture('settings_end');
}

Future<void> showSaveBar(Stage stage) async {
  await stage.showTab(HomeTabs.settings);
  await stage.tap(find.text('Incognito Mode'));
  await stage.picture('settings_changed');
}

Future<void> showKeyboard(Stage stage) async {
  await stage.tap(find.byType(TextField));
  await stage.picture('keyboard');
  FocusManager.instance.primaryFocus?.unfocus();
  await stage.rest();
  await stage.picture('keyboard_closed');
}

Future<void> showTabsCovered(Stage stage) async {
  timeDilation = 20;
  stage.push(sampleThread());
  await stage.rest(const Duration(seconds: 3));
  await stage.picture('tabs_page_change');
  timeDilation = 1;
  await stage.rest();
}
