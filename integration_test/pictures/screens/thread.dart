import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';

import 'package:freelexity/widgets/thread/images/thread_image.dart';

import '../../helpers/instant_search.dart';
import '../stage.dart';
import 'parts_page.dart';

ThreadScreen sampleThread() => ThreadScreen(
  query: 'How fast can a jaguar run?',
  searchService: InstantSearch(
    images: const [
      {'url': 'http://127.0.0.1:1/jaguar.png', 'websiteName': 'example.com'},
    ],
  ),
);

Future<void> showThread(Stage stage) async {
  await stage.open(sampleThread());
  await stage.picture('thread');
}

Future<void> showSource(Stage stage) async {
  await stage.open(sampleThread());
  await stage.tap(find.text('Sources').first);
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
