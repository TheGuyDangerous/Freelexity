import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AssistantSetup {
  AssistantSetup({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.sannidhya.freelexity/assistant_setup';

  final MethodChannel _channel;

  Future<bool?> isDefaultAssistant() async {
    try {
      return await _channel.invokeMethod<bool>('isDefaultAssistant');
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('Could not read the default assistant: $e');
      return null;
    }
  }

  Future<bool> openSystemSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openAssistantSettings') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('Could not open the assistant settings: $e');
      return false;
    }
  }
}
