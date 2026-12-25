import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('freelexity/audio_session');

/// Tells iOS that the app is done with the microphone or the speaker, so music
/// or a podcast of another app goes on. The recorder and the speech plugin
/// leave it paused. Android does this by itself.
Future<void> releaseAudioSession() async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    await _channel.invokeMethod<void>('release');
  } catch (error) {
    debugPrint('Could not release the audio session: $error');
  }
}
