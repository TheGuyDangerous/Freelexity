import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/voice_input/device_voice_setup.dart';

void main() {
  setUpDeviceVoice();

  test('an error right after the end, as on iOS, is an error', () {
    fakeAsync((time) {
      listen(time);
      speech.statusListener!('done');
      speech.error('error_network');
      time.elapse(const Duration(seconds: 1));
      expect(events, ['error error_network']);
    });
  });

  test('not understanding anything is a normal end', () {
    fakeAsync((time) {
      listen(time);
      speech.error('error_no_match');
      expect(events, ['stopped']);
    });
  });

  test('fails to start when the microphone does not open', () {
    fakeAsync((time) {
      speech.opens = false;
      engine.prepare();
      Object? error;
      engine.start(record()).catchError((Object e) => error = e);
      time.elapse(const Duration(seconds: 1));
      expect(error, isA<StateError>());
    });
  });
}
