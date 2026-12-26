import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/search/voice/voice_input_controller.dart';

import 'fake_voice_engine.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

late FakeVoiceEngine device;
late FakeVoiceEngine whisper;
late VoiceInputController voice;
late List<String> words;
late List<String> finished;

void setUpVoiceInput() {
  setUp(() {
    device = FakeVoiceEngine();
    whisper = FakeVoiceEngine();
    words = [];
    finished = [];
    voice = VoiceInputController(
      deviceEngine: device,
      whisperEngine: whisper,
      onWords: words.add,
      onFinished: finished.add,
    );
    voice.addListener(() {
      if (device.micOn || whisper.micOn) expect(voice.isListening, isTrue);
    });
  });
}

void timed(void Function(FakeAsync time) body) => fakeAsync((time) {
  body(time);
  time.flushMicrotasks();
  expect(time.pendingTimers, isEmpty, reason: 'left a timer running');
});

void startListening(FakeAsync time) {
  voice.start();
  time.flushMicrotasks();
  expect(voice.status, VoiceInputStatus.listening);
}
