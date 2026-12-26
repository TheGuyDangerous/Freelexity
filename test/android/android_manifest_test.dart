import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/platform/android_sources.dart';

void main() {
  final manifest = readSource('$androidMain/AndroidManifest.xml');

  for (final (provider, info) in [
    ('SearchBarWidgetProvider', 'widget_search_bar_info'),
    ('QuickActionsWidgetProvider', 'widget_quick_actions_info'),
  ]) {
    test('declares $provider as a widget receiver', () {
      final receiver = RegExp(
        '<receiver\\s+android:name="\\.widgets\\.$provider"'
        r'[\s\S]*?</receiver>',
      ).firstMatch(manifest)?.group(0);

      expect(receiver, isNotNull);
      expect(receiver, contains('android.appwidget.action.APPWIDGET_UPDATE'));
      expect(receiver, contains('android:resource="@xml/$info"'));
      expect(File('$widgetSources/$provider.kt').existsSync(), isTrue);
      expect(File('$androidMain/res/xml/$info.xml').existsSync(), isTrue);
    });
  }

  test('keeps Flutter from pushing widget URIs as routes', () {
    final activity = RegExp(
      r'<activity[\s\S]*?android:name="\.MainActivity"'
      r'[\s\S]*?</activity>',
    ).firstMatch(manifest)?.group(0);

    expect(
      activity,
      matches(
        RegExp(
          r'android:name="flutter_deeplinking_enabled"\s*'
          r'android:value="false"',
        ),
      ),
    );
  });

  test('keeps MainActivity singleTop so a widget tap reuses it', () {
    final activity = RegExp(
      r'<activity\s[^>]*android:name="\.MainActivity"'
      r'[^>]*>',
    ).firstMatch(manifest)?.group(0);

    expect(activity, contains('android:launchMode="singleTop"'));
  });
}
