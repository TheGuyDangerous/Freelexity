import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

List<MethodCall> mockToastChannel() {
  return _mockChannel(const MethodChannel('PonnamKarthik/fluttertoast'), true);
}

List<MethodCall> mockTtsChannel() {
  return _mockChannel(const MethodChannel('flutter_tts'), 1);
}

List<MethodCall> mockAudioSessionChannel() {
  return _mockChannel(const MethodChannel('freelexity/audio_session'), null);
}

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
