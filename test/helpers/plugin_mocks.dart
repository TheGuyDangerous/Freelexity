import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

List<MethodCall> mockToastChannel() =>
    mockChannel('PonnamKarthik/fluttertoast', (_) => true);

List<MethodCall> mockTtsChannel() => mockChannel('flutter_tts', (_) => 1);

List<MethodCall> mockAudioSessionChannel() =>
    mockChannel('freelexity/audio_session', (_) => null);

void mockDocumentsFolder(String path) {
  mockChannel('plugins.flutter.io/path_provider', (_) => path);
}

List<MethodCall> mockChannel(
  String name,
  Object? Function(MethodCall call) answer,
) {
  final channel = MethodChannel(name);
  final calls = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    calls.add(call);
    return answer(call);
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return calls;
}
