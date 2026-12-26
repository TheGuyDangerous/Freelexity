import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app/plugin_mocks.dart';

class FakeSpeechChannel {
  static const String _name = 'plugin.csdcorp.com/speech_to_text';

  bool micOn = false;
  bool micAllowed = true;

  FakeSpeechChannel() {
    mockChannel(_name, _onSpeechCall);
    mockChannel(
      'com.llfbandit.record/messages',
      (call) => call.method == 'hasPermission' ? micAllowed : null,
    );
  }

  Object? _onSpeechCall(MethodCall call) {
    switch (call.method) {
      case 'initialize' || 'has_permission':
        return micAllowed;
      case 'listen':
        micOn = true;
        _report('notifyStatus', 'listening');
        return true;
      case 'stop' || 'cancel':
        if (!micOn) return false;
        micOn = false;
        _report('notifyStatus', 'notListening');
        _report('notifyStatus', 'done');
        return true;
    }
    return null;
  }

  void hear(String words, List<String>? phrases, bool isFinal) {
    _report(
      'textRecognition',
      jsonEncode({
        'alternates': [
          {
            'recognizedWords': words,
            'recognizedPhrases': phrases,
            'confidence': 0.9,
          },
        ],
        'resultType': isFinal ? 2 : 0,
      }),
    );
  }

  void _report(String method, String argument) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          _name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, argument),
          ),
          (_) {},
        );
  }
}
