import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String threadFile(Object contents) {
  final dir = Directory.systemTemp.createTempSync('loading_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/thread.json');
  file.writeAsStringSync(jsonEncode(contents));
  return file.path;
}
