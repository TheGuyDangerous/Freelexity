import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/platform/android_sources.dart';

void main() {
  final manifest = readSource('$androidMain/AndroidManifest.xml');

  for (final permission in [
    'POST_NOTIFICATIONS',
    'RUN_USER_INITIATED_JOBS',
    'FOREGROUND_SERVICE_DATA_SYNC',
  ]) {
    test('asks for $permission', () {
      expect(manifest, contains('"android.permission.$permission"'));
    });
  }

  test('lets downloads run in a foreground service before Android 14', () {
    expect(
      manifest,
      matches(
        RegExp(
          r'SystemForegroundService"\s*'
          r'android:foregroundServiceType="dataSync"\s*'
          r'tools:node="merge"',
        ),
      ),
    );
  });

  test('tells the app about downloads, not the voice overlay', () {
    final activity = readSource(
      '$androidMain/kotlin/com/sannidhya/freelexity/MainActivity.kt',
    );

    expect(
      activity,
      matches(
        RegExp(
          r'BDPlugin\.firstBackgroundChannel = null\s*'
          r'super\.configureFlutterEngine',
        ),
      ),
    );
  });

  test('names the notification buttons in every language', () {
    final names = [
      for (final folder in ['values', 'values-es', 'values-fr', 'values-hi'])
        RegExp('name="(bg_downloader_[a-z_]+)"')
            .allMatches(
              File('$androidMain/res/$folder/download_strings.xml')
                  .readAsStringSync(),
            )
            .map((match) => match.group(1))
            .toSet(),
    ];

    expect(names.first, hasLength(5));
    expect(names, everyElement(names.first));
  });
}
