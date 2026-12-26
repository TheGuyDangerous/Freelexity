import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../helpers/speech/device_speech_setup.dart';

void main() {
  setUpDeviceSpeech();

  test('turns "no match" and timeouts into no-speech errors', () async {
    await start();

    speech.error('error_no_match');
    speech.error('error_speech_timeout');
    speech.error('error_network');

    expect(errors.map((e) => e.kind), [
      SpeechInputErrorKind.noSpeech,
      SpeechInputErrorKind.noSpeech,
      SpeechInputErrorKind.failed,
    ]);
  });

  test('a done status ends the input', () async {
    await start();

    speech.status(SpeechToText.doneStatus);

    expect(ends, 1);
  });

  test('cancel stops the recogniser and ignores what comes after', () async {
    await start();

    await input.cancel();
    speech.result('ignored', isFinal: true);
    speech.levelListener!(8);
    speech.error('error_network');

    expect(speech.cancelCalls, 1);
    expect(words, isEmpty);
    expect(levels, isEmpty);
    expect(errors, isEmpty);
    expect(ends, 0);
  });
}
