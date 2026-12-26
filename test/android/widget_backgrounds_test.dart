import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/home_widget_colors.dart';
import 'package:freelexity/services/quick_actions/home_widget_look.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/platform/android_sources.dart';

void main() {
  Map<String, String> colors(String folder) => {
    for (final match in RegExp(
      r'<color name="(\w+)">([^<]+)</color>',
    ).allMatches(readSource('$androidMain/res/$folder/widget_colors.xml')))
      match.group(1)!: match.group(2)!,
  };

  test('every background has a dark and a light version the providers use', () {
    final providers =
        readSource('$widgetSources/SearchBarWidgetProvider.kt') +
        readSource('$widgetSources/QuickActionsWidgetProvider.kt');
    for (final drawable in [
      'widget_background',
      'widget_action_background',
      'widget_search_bar_background',
      'widget_voice_background',
    ]) {
      for (final variant in ['dark', 'light']) {
        final file = '$androidMain/res/drawable/${drawable}_$variant.xml';
        expect(File(file).existsSync(), isTrue, reason: file);
        expect(
          readSource(file),
          contains('_$variant"'),
          reason: '$file uses the $variant colors',
        );
        expect(providers, contains('R.drawable.${drawable}_$variant'));
      }
    }
  });

  test('follow the phone\'s dark mode before the app has run', () {
    final day = colors('values');
    final night = colors('values-night');
    final roles = widgetColorRoles(
      ColorScheme.fromSeed(seedColor: Colors.blue),
    );

    for (final name in roles.keys) {
      expect(day[name], '@color/${name}_light', reason: name);
      expect(night[name], '@color/${name}_dark', reason: name);
    }
  });

  for (final brightness in Brightness.values) {
    test('the ${brightness.name} colours are the app\'s blue scheme', () {
      final defined = colors('values');
      final roles = widgetColorRoles(
        ColorScheme.fromSeed(seedColor: Colors.blue, brightness: brightness),
      );

      for (final MapEntry(:key, :value) in roles.entries) {
        expect(
          defined['${key}_${brightness.name}'],
          HomeWidgetLook.hex(value).replaceFirst('#FF', '#'),
          reason: key,
        );
      }
    });
  }
}
