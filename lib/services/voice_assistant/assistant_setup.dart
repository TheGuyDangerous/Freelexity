import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Asks Android whether Freelexity is the default digital assistant and
/// opens the screen where the user picks one.
///
/// Talks to `MainActivity` (Kotlin); elsewhere there is no assistant to
/// set up, so [isDefaultAssistant] answers null and [openSystemSettings]
/// false.
class AssistantSetup {
  AssistantSetup({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  /// Must match `MainActivity.ASSISTANT_SETUP_CHANNEL` in Kotlin.
  static const String channelName = 'com.sannidhya.freelexity/assistant_setup';

  final MethodChannel _channel;

  /// Whether the user picked Freelexity as the digital assistant app, or
  /// null when that cannot be told.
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

  /// Opens Android's digital assistant settings (or its default apps list
  /// when a phone has no such screen). Returns whether a screen opened.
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
