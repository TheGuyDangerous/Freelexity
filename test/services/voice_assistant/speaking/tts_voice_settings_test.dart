import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/speaking/tts_speech_output.dart';

import '../../../helpers/speech/fake_flutter_tts.dart';

void main() {
  late FakeFlutterTts tts;
  late TtsSpeechOutput output;
  setUp(() {
    tts = FakeFlutterTts();
    output = TtsSpeechOutput(tts: tts);
  });

  test('sets the voice up once, like the thread screen does', () async {
    unawaited(output.speak('One.'));
    await pumpEventQueue();
    tts.onComplete!();
    unawaited(output.speak('Two.'));
    await pumpEventQueue();
    tts.onComplete!();

    expect(tts.calls.where((c) => c.startsWith('language')), [
      'language en-US',
    ]);
    expect(tts.calls, containsAll(['pitch 1.0', 'rate 0.5', 'await false']));
    expect(tts.spoken, ['One.', 'Two.']);
  });

  test('uses the voice and speed picked in Settings', () async {
    output = TtsSpeechOutput(
      tts: tts,
      voiceName: 'fr-fr-x-frd-local',
      voiceLocale: 'fr-FR',
      speechRate: 0.7,
    );

    unawaited(output.speak('Bonjour.'));
    await pumpEventQueue();

    expect(tts.calls, contains('voice fr-fr-x-frd-local fr-FR'));
    expect(tts.calls.lastWhere((c) => c.startsWith('rate')), 'rate 0.7');
    expect(tts.spoken, ['Bonjour.']);
  });

  test('keeps the default voice when the picked one is gone', () async {
    tts.voiceError = Exception('voice not installed');
    output = TtsSpeechOutput(
      tts: tts,
      voiceName: 'removed',
      voiceLocale: 'en-GB',
    );

    unawaited(output.speak('Hello.'));
    await pumpEventQueue();

    expect(tts.spoken, ['Hello.']);
  });

  test('keeps the default voice when none is picked', () async {
    unawaited(output.speak('Hello.'));
    await pumpEventQueue();

    expect(tts.calls.where((c) => c.startsWith('voice')), isEmpty);
  });
}
