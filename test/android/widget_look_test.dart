import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/services/quick_actions/home_widget_look.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/platform/android_sources.dart';

void main() {
  final look = readSource('$widgetSources/WidgetLook.kt');
  final darkLook = HomeWidgetLook.from(
    ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
    ),
    lookupAppLocalizations(const Locale('en')),
  );

  test('WidgetLook.kt reads every key the app saves', () {
    final keys = kotlinConstants('$widgetSources/WidgetLook.kt').values.toSet();

    expect(keys, darkLook.toWidgetData().keys.toSet());
  });

  test('only calls methods every Android version allows on a widget', () {
    final calls = RegExp(r'views\.(set\w+)\(').allMatches(look);
    expect(calls.map((m) => m.group(1)).toSet(), {'setInt', 'setTextColor'});
    final reflected = RegExp(r'setInt\(viewId, "(\w+)"')
        .allMatches(look)
        .map((m) => m.group(1))
        .toSet();
    expect(reflected, {'setBackgroundResource', 'setColorFilter'});
  });

  test('the providers set the texts and colours of every view', () {
    final searchBar = readSource('$widgetSources/SearchBarWidgetProvider.kt');
    final quickActions = readSource(
      '$widgetSources/QuickActionsWidgetProvider.kt',
    );

    expect(searchBar, contains('setTextViewText(R.id.widget_search_hint'));
    expect(searchBar, contains('look.icon(this, R.id.widget_search_logo)'));
    expect(searchBar, contains('WidgetLook.TEXT_SEARCH_HINT'));
    expect(searchBar, contains('WidgetLook.TEXT_VOICE'));
    for (final key in [
      'TEXT_CAMERA',
      'TEXT_GALLERY',
      'TEXT_VOICE',
      'TEXT_TEXT',
    ]) {
      expect(quickActions, contains('WidgetLook.$key'), reason: key);
    }
    expect(
      layoutIds('widget_search_bar'),
      containsAll(['widget_search_hint', 'widget_search_logo']),
    );
    for (final layout in [
      'widget_quick_actions',
      'widget_quick_actions_grid',
    ]) {
      expect(
        layoutIds(layout),
        contains('widget_quick_actions'),
        reason: layout,
      );
    }
  });
}
