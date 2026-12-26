import 'package:flutter/services.dart';

import '../../utils/assistant_launch.dart';

/// Talks to `AssistantActivity` on Android: close the overlay, open the
/// app or its settings, and hear about a new assist gesture while the
/// overlay is already open.
class AssistantPlatformBridge {
  AssistantPlatformBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  /// Must match `AssistantActivity.CHANNEL` in Kotlin.
  static const String channelName = 'com.sannidhya.freelexity/assistant';

  final MethodChannel _channel;

  /// Closes the overlay activity.
  Future<void> finish() async {
    try {
      await _channel.invokeMethod<void>('finish');
    } on MissingPluginException {
      // Not started by AssistantActivity (e.g. in a test harness).
      await SystemNavigator.pop();
    }
  }

  /// Opens Freelexity's page in system settings (to allow the microphone).
  Future<void> openAppSettings() => _invoke('openAppSettings');

  /// Opens the full app (and closes the overlay).
  Future<void> openApp() => _invoke('openApp');

  /// Opens the full app (and closes the overlay) like [openApp], and says
  /// whether it could: false outside the Android overlay.
  Future<bool> tryOpenApp() async {
    try {
      await _channel.invokeMethod<void>('openApp');
      return true;
    } on MissingPluginException {
      return false;
    }
  }

  /// [onRelaunch] runs when the assist gesture fires again while the
  /// overlay is open. Pass null to stop listening.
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
      // Nothing to open outside the Android overlay.
    }
  }
}
