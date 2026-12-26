import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import 'home_widget_look.dart';

class HomeWidgetSync {
  static const List<String> androidProviders = [
    'com.sannidhya.freelexity.widgets.SearchBarWidgetProvider',
    'com.sannidhya.freelexity.widgets.QuickActionsWidgetProvider',
  ];

  HomeWidgetLook? _applied;

  Future<void> apply(HomeWidgetLook look) async {
    if (look == _applied) return;
    _applied = look;
    try {
      for (final MapEntry(:key, :value) in look.toWidgetData().entries) {
        await HomeWidget.saveWidgetData<String>(key, value);
      }
      for (final provider in androidProviders) {
        await HomeWidget.updateWidget(qualifiedAndroidName: provider);
      }
    } on MissingPluginException {
      return;
    } on PlatformException catch (e) {
      debugPrint('Could not update the home screen widgets: $e');
      _applied = null;
    }
  }
}
