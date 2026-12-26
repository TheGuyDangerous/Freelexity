import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final project = File('ios/Runner.xcodeproj/project.pbxproj')
      .readAsStringSync();

  Set<String> settings(String name) =>
      RegExp('\\b$name = (.*);')
          .allMatches(project)
          .map((match) => match.group(1)!)
          .toSet();

  test('uses the same id as the Android app', () {
    expect(settings('PRODUCT_BUNDLE_IDENTIFIER'), {
      'com.sannidhya.freelexity',
      'com.sannidhya.freelexity.RunnerTests',
    });
    expect(
      File('android/app/build.gradle').readAsStringSync(),
      contains('"com.sannidhya.freelexity"'),
    );
  });

  test('targets iOS 15, the oldest version Xcode 27 can build for', () {
    expect(settings('IPHONEOS_DEPLOYMENT_TARGET'), {'15.0'});
    expect(
      File('ios/Podfile').readAsStringSync(),
      contains("platform :ios, '15.0'"),
    );
  });

  test('keeps signing teams out of the repository', () {
    expect(settings('DEVELOPMENT_TEAM'), isEmpty);
    expect(
      File('ios/.gitignore').readAsLinesSync(),
      contains('Flutter/Local.xcconfig'),
    );
  });

  for (final config in ['Debug', 'Release']) {
    test('$config builds pick up a local signing team', () {
      expect(
        File('ios/Flutter/$config.xcconfig').readAsLinesSync(),
        contains('#include? "Local.xcconfig"'),
      );
    });
  }
}
