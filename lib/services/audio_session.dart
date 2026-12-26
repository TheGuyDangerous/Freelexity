import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('freelexity/audio_session');

Future<void> releaseAudioSession() async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    await _channel.invokeMethod<void>('release');
  } catch (error) {
    debugPrint('Could not release the audio session: $error');
  }
}
