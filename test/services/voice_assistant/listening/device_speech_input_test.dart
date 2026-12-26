import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/speech/device_speech_setup.dart';

void main() {
  setUpDeviceSpeech();

  test('is ready when the recogniser initialises', () async {
    expect(await input.prepare(), SpeechReadiness.ready);
  });

  test('reports a denied permission', () async {
    speech
      ..initializeResult = false
      ..permission = false;

    expect(await input.prepare(), SpeechReadiness.permissionDenied);
  });

  test('reports a missing recogniser when permission is fine', () async {
    speech.initializeResult = false;

    expect(await input.prepare(), SpeechReadiness.unavailable);
  });

  test('listens with partial results and a pause timeout', () async {
    await start();

    expect(speech.listening, isTrue);
    expect(speech.usedOptions!.partialResults, isTrue);
    expect(speech.usedOptions!.cancelOnError, isTrue);
    expect(speech.usedPauseFor, const Duration(seconds: 3));
    expect(speech.usedListenFor, const Duration(seconds: 30));
  });

  test('passes partial words on and ends on the final result', () async {
    await start();

    speech.result('what is');
    speech.result('what is a quasar', isFinal: true);

    expect(words, ['what is', 'what is a quasar']);
    expect(ends, 1);
    expect(await input.stop(), 'what is a quasar');
  });

  test('stop waits for the final result that follows it', () async {
    await start();
    speech.result('how far is the');
    speech.finalAfterStop = 'how far is the moon';

    final result = await input.stop();

    expect(speech.stopCalls, 1);
    expect(result, 'how far is the moon');
  });

  test(
    'stop settles for the partial words when no final result comes',
    () async {
      await start();
      speech.result('half a question');

      expect(await input.stop(), 'half a question');
    },
  );

  test('maps the Android RMS level to 0..1', () async {
    await start();

    speech.levelListener!(-2);
    speech.levelListener!(4);
    speech.levelListener!(10);
    speech.levelListener!(25);

    expect(levels, [0.0, 0.5, 1.0, 1.0]);
  });
}
