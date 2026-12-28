import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/thread/images/thread_image.dart';
import 'package:freelexity/widgets/thread/thread_section_list.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/instant_search.dart';
import '../sample_answer.dart';
import '../stage.dart';
import 'parts_page.dart';

ThreadScreen sampleThread() => ThreadScreen(
  query: sampleAnswer['query'] as String,
  savedSections: [sampleAnswer],
  searchService: InstantSearch(),
);

Finder get threadList => find.descendant(
  of: find.byType(ThreadSectionList),
  matching: find.byType(SingleChildScrollView),
);

Future<void> showThread(Stage stage) async {
  await stage.open(sampleThread());
  await stage.picture('thread');
  await stage.tester.drag(threadList.first, const Offset(0, -470));
  await stage.rest();
  await stage.picture('thread_middle');
  await stage.tester.drag(threadList.first, const Offset(0, -3000));
  await stage.rest();
  await stage.picture('thread_end');
}

Future<void> showSource(Stage stage) async {
  await stage.open(sampleThread());
  await stage.tap(find.text('Sources').first);
  await stage.picture('sources');
  await stage.tap(find.text('example.com').first);
  await stage.picture('source');
}

Future<void> showImage(Stage stage) async {
  await stage.open(sampleThread());
  await stage.tap(find.byType(ThreadImage).first);
  await stage.picture('image');
}

Future<void> showPageChange(Stage stage) async {
  await stage.open(const PartsPage());
  timeDilation = 20;
  stage.push(sampleThread());
  await stage.rest(const Duration(seconds: 3));
  await stage.picture('page_change');
  timeDilation = 1;
  await stage.rest();
  await stage.picture('page_changed');
}
