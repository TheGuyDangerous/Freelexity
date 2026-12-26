import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers the fluttertoast platform channel so a toast does not fail with a
/// MissingPluginException, and returns the calls it receives.
///
/// The handler is removed again when the current test ends.
List<MethodCall> mockToastChannel() {
  return _mockChannel(const MethodChannel('PonnamKarthik/fluttertoast'), true);
}

/// Answers the flutter_tts platform channel with success for every call.
List<MethodCall> mockTtsChannel() {
  return _mockChannel(const MethodChannel('flutter_tts'), 1);
}

/// Answers the iOS app's own audio session channel.
List<MethodCall> mockAudioSessionChannel() {
  return _mockChannel(const MethodChannel('freelexity/audio_session'), null);
}

/// Makes [path] the app's documents folder.
void mockDocumentsFolder(String path) {
  _mockChannel(const MethodChannel('plugins.flutter.io/path_provider'), path);
}

List<MethodCall> _mockChannel(MethodChannel channel, Object? reply) {
  final calls = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    calls.add(call);
    return reply;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return calls;
}
