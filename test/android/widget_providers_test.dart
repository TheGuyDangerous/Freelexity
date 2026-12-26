import 'package:flutter_test/flutter_test.dart';

import '../helpers/platform/android_sources.dart';

void main() {
  test('bind every button of the quick actions widget to an action', () {
    final source = readSource('$widgetSources/QuickActionsWidgetProvider.kt');
    final bindings = {
      for (final match in RegExp(
        r'R\.id\.(\w+) to QuickActionUris\.(\w+)',
      ).allMatches(source))
        match.group(1)!: match.group(2)!,
    };

    expect(bindings, {
      'widget_action_camera': 'CAMERA',
      'widget_action_gallery': 'GALLERY',
      'widget_action_voice': 'VOICE',
      'widget_action_text': 'SEARCH',
    });
    for (final layout in [
      'widget_quick_actions',
      'widget_quick_actions_grid',
    ]) {
      expect(layoutIds(layout), containsAll(bindings.keys), reason: layout);
    }
  });

  test('bind the search bar to search and its mic to voice', () {
    final source = readSource('$widgetSources/SearchBarWidgetProvider.kt');

    expect(
      source,
      matches(
        RegExp(
          r'R\.id\.widget_search_bar,\s*'
          r'QuickActionUris\.launch\(context, QuickActionUris\.SEARCH\)',
        ),
      ),
    );
    expect(
      source,
      matches(
        RegExp(
          r'R\.id\.widget_search_voice,\s*'
          r'QuickActionUris\.launch\(context, QuickActionUris\.VOICE\)',
        ),
      ),
    );
    expect(
      layoutIds('widget_search_bar'),
      containsAll(['widget_search_bar', 'widget_search_voice']),
    );
  });
}
