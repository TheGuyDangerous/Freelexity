import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:freelexity/utils/audio_helpers.dart';

import 'helpers/simulator.dart';

void main() {
  prepareSimulator();

  testWidgets('reading aloud and giving the sound back works', (tester) async {
    final tts = FlutterTts();
    final done = <String>[];
    tts.setCompletionHandler(() => done.add('read'));
    await speakAloud(tts, 'Hello');
    for (var i = 0; i < 200 && done.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(done, ['read']);

    await const MethodChannel('freelexity/audio_session')
        .invokeMethod<void>('release');
  });
}
