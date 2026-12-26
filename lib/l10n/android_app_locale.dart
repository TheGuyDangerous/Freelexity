import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AndroidAppLocale {
  AndroidAppLocale({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.sannidhya.freelexity/app_locale';

  final MethodChannel _channel;

  Future<String?> read() async {
    try {
      final tag = await _channel.invokeMethod<String>('getApplicationLocale');
      if (tag == null || tag.isEmpty) return null;
      return tag.split(RegExp('[-_]')).first.toLowerCase();
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('Could not read the app language from Android: $e');
      return null;
    }
  }

  Future<bool> write(String? languageCode) async {
    try {
      return await _channel.invokeMethod<bool>(
            'setApplicationLocale',
            languageCode,
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('Could not set the app language in Android: $e');
      return false;
    }
  }
}
