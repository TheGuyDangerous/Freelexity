import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String threadFile(String contents) {
  final dir = Directory.systemTemp.createTempSync('thread_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/thread.json');
  file.writeAsStringSync(contents);
  return file.path;
}
