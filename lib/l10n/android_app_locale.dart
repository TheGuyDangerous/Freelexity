import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The app's language in Android's own settings (Android 13 and later:
/// Settings > Apps > Freelexity > Language), kept in step with the picker
/// in the app's settings.
///
/// Talks to `MainActivity`; on older Android versions, on iOS and in the
/// assistant overlay there is no such setting, so [read] answers null and
/// [write] does nothing.
class AndroidAppLocale {
  AndroidAppLocale({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  /// Must match `MainActivity.APP_LOCALE_CHANNEL` in Kotlin.
  static const String channelName = 'com.sannidhya.freelexity/app_locale';

  final MethodChannel _channel;

  /// The language code picked for the app in Android's settings, such as
  /// `es`, or null when the app follows the phone's language.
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

  /// Sets the app's language in Android's settings to [languageCode], or to
  /// the phone's language when it is null.
  Future<bool> write(String? languageCode) async {
    try {
      return await _channel.invokeMethod<bool>(
            'setApplicationLocale',
            languageCode,
          ) ??
          false;
    } on MissingPluginException {
      // No Android setting to keep in step.
      return false;
    } on PlatformException catch (e) {
      debugPrint('Could not set the app language in Android: $e');
      return false;
    }
  }
}
