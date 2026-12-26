import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/preferred_speech_input.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/speech/fake_speech_input.dart';

void main() {
  late FakeSpeechInput device;
  late FakeSpeechInput whisper;
  late PreferredSpeechInput input;

  final callbacks = SpeechInputCallbacks(
    onWords: (_) {},
    onLevel: (_) {},
    onEnd: () {},
    onError: (_) {},
  );

  setUp(() {
    device = FakeSpeechInput()..finalWords = 'from device';
    whisper = FakeSpeechInput()..finalWords = 'from whisper';
    input = PreferredSpeechInput(device: device, whisper: whisper);
  });

  test('uses the device recogniser by default', () async {
    SharedPreferences.setMockInitialValues({});

    await input.prepare();
    await input.start(callbacks);

    expect(input.current, same(device));
    expect(device.startCalls, 1);
    expect(await input.stop(), 'from device');
    expect(whisper.prepareCalls, 0);
  });

  test('uses the device recogniser when Whisper has no Groq key', () async {
    SharedPreferences.setMockInitialValues({'useWhisperModel': true});

    await input.prepare();

    expect(input.current, same(device));
  });

  test('uses Whisper when it is turned on in settings', () async {
    SharedPreferences.setMockInitialValues({
      'useWhisperModel': true,
      'groqApiKey': 'gsk',
    });

    expect(await input.prepare(), SpeechReadiness.ready);
    await input.start(callbacks);
    await input.cancel();

    expect(input.current, same(whisper));
    expect(whisper.startCalls, 1);
    expect(whisper.cancelCalls, 1);
    expect(device.prepareCalls, 0);
  });

  test('reads the setting again for every question', () async {
    var useWhisper = false;
    input = PreferredSpeechInput(
      device: device,
      whisper: whisper,
      useWhisper: () async => useWhisper,
    );

    await input.prepare();
    expect(input.current, same(device));

    useWhisper = true;
    await input.prepare();
    expect(input.current, same(whisper));
    expect(await input.stop(), 'from whisper');
  });

  test('passes on the readiness of the chosen input', () async {
    SharedPreferences.setMockInitialValues({
      'useWhisperModel': true,
      'groqApiKey': 'gsk',
    });
    whisper.readiness = SpeechReadiness.permissionDenied;

    expect(await input.prepare(), SpeechReadiness.permissionDenied);
  });
}
