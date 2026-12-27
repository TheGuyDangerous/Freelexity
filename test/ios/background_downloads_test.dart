import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final delegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();

  test('hands finished background downloads to the downloader', () {
    expect(delegate, contains('handleEventsForBackgroundURLSession'));
    expect(delegate, contains('BDPlugin.handleEventsForBackgroundURLSession('));
  });

  test('answers how much storage is free', () {
    expect(delegate, contains('"com.sannidhya.freelexity/device"'));
    expect(delegate, contains('"freeBytes"'));
  });
}
