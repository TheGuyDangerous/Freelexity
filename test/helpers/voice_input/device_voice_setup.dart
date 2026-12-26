import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/device_voice_engine.dart';
import 'package:freelexity/services/voice_input/voice_engine.dart';

import 'fake_speech_engine.dart';

late FakeSpeechEngine speech;
late DeviceVoiceEngine engine;
late List<String> events;

void setUpDeviceVoice() {
  setUp(() {
    speech = FakeSpeechEngine();
    engine = DeviceVoiceEngine(speech: speech);
    events = [];
  });
}

VoiceEngineEvents record([String session = '']) => VoiceEngineEvents(
  onWords: (words) => events.add('${session}words $words'),
  onSpeech: () => events.add('${session}speech'),
  onStopped: () => events.add('${session}stopped'),
  onError: (error) => events.add('${session}error $error'),
);

void listen(FakeAsync time) {
  engine.prepare();
  engine.start(record());
  time.flushMicrotasks();
  expect(speech.micOn, isTrue);
}

String? Function() result() {
  String? words;
  engine.result().then((value) => words = value);
  return () => words;
}
