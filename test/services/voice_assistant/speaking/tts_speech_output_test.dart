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

  test('speak completes only when the engine says it is done', () async {
    var done = false;
    final speaking = output.speak('Paris is the capital of France.');
    unawaited(speaking.then((_) => done = true));
    await pumpEventQueue();
    expect(done, isFalse);

    tts.onComplete!();
    await speaking;
    expect(done, isTrue);
  });

  test('stop ends the pending speak', () async {
    final speaking = output.speak('A long answer.');
    await pumpEventQueue();

    await output.stop();

    await expectLater(speaking, completes);
    expect(tts.calls, contains('stop'));
  });

  test('an engine error fails the speak', () async {
    final speaking = output.speak('Hello.');
    await pumpEventQueue();

    tts.onError!('synthesis error');

    await expectLater(speaking, throwsStateError);
  });

  test('a refused speak fails straight away', () async {
    tts.speakResult = 0;

    await expectLater(output.speak('Hello.'), throwsStateError);
  });

  test('blank text is not sent to the engine', () async {
    await output.speak('   ');

    expect(tts.spoken, isEmpty);
  });
}
