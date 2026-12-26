import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/voice_input/device_voice_setup.dart';

void main() {
  setUpDeviceVoice();

  test('cancelling does not wait for a microphone that does not open', () {
    fakeAsync((time) {
      speech.opens = false;
      engine.prepare();
      var ended = false;
      engine
          .start(record())
          .catchError((Object _) {})
          .whenComplete(() => ended = true);
      time.flushMicrotasks();
      engine.cancel();
      time.flushMicrotasks();
      expect(ended, isTrue);
      expect(time.pendingTimers, isEmpty);
    });
  });

  test('cancelling closes the microphone and reports nothing more', () {
    fakeAsync((time) {
      listen(time);
      engine.cancel();
      speech
        ..words('late')
        ..error('error_client');
      speech.statusListener!('done');
      time.elapse(const Duration(seconds: 1));
      expect(speech.micOn, isFalse);
      expect(events, isEmpty);
    });
  });

  test('late news about the last session does not end the next one', () {
    fakeAsync((time) {
      listen(time);
      engine.cancel();
      speech.opens = false;
      engine.start(record('second '));
      time.flushMicrotasks();
      speech.statusListener!('notListening');
      speech.statusListener!('listening');
      time.elapse(const Duration(seconds: 2));
      expect(events, isEmpty);
    });
  });
}
