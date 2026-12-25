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
