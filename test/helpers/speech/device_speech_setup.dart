import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/device_speech_input.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import 'fake_speech_to_text.dart';

late FakeSpeechToText speech;
late DeviceSpeechInput input;
late List<String> words;
late List<double> levels;
late List<SpeechInputException> errors;
late int ends;

void setUpDeviceSpeech() {
  setUp(() {
    speech = FakeSpeechToText();
    input = DeviceSpeechInput(
      speech: speech,
      finalResultTimeout: const Duration(milliseconds: 20),
    );
    words = [];
    levels = [];
    errors = [];
    ends = 0;
  });
}

Future<void> start() async {
  expect(await input.prepare(), SpeechReadiness.ready);
  await input.start(
    SpeechInputCallbacks(
      onWords: words.add,
      onLevel: levels.add,
      onEnd: () => ends++,
      onError: errors.add,
    ),
  );
}
