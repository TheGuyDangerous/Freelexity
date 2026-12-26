import 'package:flutter/services.dart';
import 'package:freelexity/l10n/android_app_locale.dart';

import '../app/plugin_mocks.dart';

class AndroidSettings {
  final bool hasSetting;
  final List<String?> writes = [];
  String? tag;

  AndroidSettings(this.tag, {this.hasSetting = true}) {
    mockChannel(AndroidAppLocale.channelName, _answer);
  }

  Object? _answer(MethodCall call) {
    switch (call.method) {
      case 'getApplicationLocale':
        return hasSetting ? tag : null;
      case 'setApplicationLocale':
        writes.add(call.arguments as String?);
        if (hasSetting) tag = call.arguments as String?;
        return hasSetting;
    }
    return null;
  }
}
