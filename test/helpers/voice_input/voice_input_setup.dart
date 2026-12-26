import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/search/voice/voice_input_controller.dart';
import 'package:freelexity/screens/search/voice/voice_input_status.dart';

import 'fake_voice_engine.dart';

late FakeVoiceEngine device;
late VoiceInputController voice;
late List<String> words;
late List<String> finished;

void setUpVoiceInput() {
  setUp(() {
    device = FakeVoiceEngine();
    words = [];
    finished = [];
    voice = VoiceInputController(
      engine: device,
      onWords: words.add,
      onFinished: finished.add,
    );
    voice.addListener(() {
      if (device.micOn) expect(voice.isListening, isTrue);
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
