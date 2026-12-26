import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/device_voice_engine.dart';

import '../../helpers/voice_input/device_voice_setup.dart';

import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

void main() {
  setUpDeviceVoice();

  test('tells a missing permission from a missing recogniser', () async {
    expect(await engine.prepare(), SpeechReadiness.ready);

    speech
      ..initialized = false
      ..available = false;
    expect(await engine.prepare(), SpeechReadiness.unavailable);
    speech.allowed = false;
    expect(await engine.prepare(), SpeechReadiness.permissionDenied);
  });

  test('reports the words, and returns the final ones after stopping', () {
    fakeAsync((time) {
      listen(time);
      speech.words('why is');
      engine.stop();
      final words = result();
      time.flushMicrotasks();
      expect(speech.micOn, isFalse);
      expect(words(), isNull);

      speech.words('Why is the sky blue', isFinal: true);
      time.flushMicrotasks();
      expect(words(), 'Why is the sky blue');
      expect(events, ['words why is', 'words Why is the sky blue']);
      expect(time.pendingTimers, isEmpty);
    });
  });

  test('settles for the last words when no final ones come', () {
    fakeAsync((time) {
      listen(time);
      speech.words('why is');
      engine.stop();
      final words = result();
      time.elapse(const Duration(milliseconds: 1500));
      expect(words(), 'why is');
    });
  });

  test('an empty final result does not lose the words', () {
    fakeAsync((time) {
      listen(time);
      speech.words('why is');
      speech.words('', isFinal: true);
      final words = result();
      time.flushMicrotasks();
      expect(words(), 'why is');
    });
  });

  test('reports once that the recogniser ended by itself', () {
    fakeAsync((time) {
      listen(time);
      speech.statusListener!('notListening');
      speech.statusListener!('done');
      time.elapse(const Duration(seconds: 1));
      expect(events, ['stopped']);
    });
  });

  test('a second engine on the shared plugin gets the reports', () {
    fakeAsync((time) {
      listen(time);
      engine.cancel();
      engine = DeviceVoiceEngine(speech: speech);
      engine.prepare();
      time.flushMicrotasks();
      engine.start(record('second '));
      time.flushMicrotasks();
      speech.statusListener!('done');
      time.elapse(const Duration(seconds: 1));
      expect(events, ['second stopped']);
    });
  });
}
