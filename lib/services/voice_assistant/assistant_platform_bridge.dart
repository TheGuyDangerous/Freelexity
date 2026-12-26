import 'package:flutter/services.dart';

import '../../utils/assistant_launch.dart';

class AssistantPlatformBridge {
  AssistantPlatformBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.sannidhya.freelexity/assistant';

  final MethodChannel _channel;

  Future<void> finish() async {
    try {
      await _channel.invokeMethod<void>('finish');
    } on MissingPluginException {
      await SystemNavigator.pop();
    }
  }

  Future<void> openAppSettings() => _invoke('openAppSettings');

  Future<void> openApp() => _invoke('openApp');

  Future<bool> tryOpenApp() async {
    try {
      await _channel.invokeMethod<void>('openApp');
      return true;
    } on MissingPluginException {
      return false;
    }
  }

  void setRelaunchHandler(void Function(AssistantLaunch launch)? onRelaunch) {
    if (onRelaunch == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'relaunch') {
        final route = call.arguments is String
            ? call.arguments as String
            : null;
        onRelaunch(AssistantLaunch.fromRoute(route));
      }
      return null;
    });
  }

  Future<void> _invoke(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      return;
    }
  }
}
