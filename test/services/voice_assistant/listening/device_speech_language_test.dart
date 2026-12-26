import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/listening/device_speech_input.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/speech/device_speech_setup.dart';

void main() {
  setUpDeviceSpeech();

  DeviceSpeechInput inputIn(String? appLanguage, List<Locale> phone) =>
      DeviceSpeechInput(
        speech: speech,
        appLanguage: () => appLanguage,
        phoneLocales: () => phone,
      );

  Future<void> listenWith(DeviceSpeechInput input) async {
    expect(await input.prepare(), SpeechReadiness.ready);
    await input.start(
      SpeechInputCallbacks(
        onWords: (_) {},
        onLevel: (_) {},
        onEnd: () {},
        onError: (_) {},
      ),
    );
  }

  test('listens in the app language, in the phone region for it', () async {
    speech.languages = ['en-US', 'es-ES', 'es-MX', 'fr-FR'];

    await listenWith(inputIn('es', const [Locale('es', 'MX')]));

    expect(speech.listenedIn, ['es-MX']);
  });

  test('takes any region of the app language the recogniser has', () async {
    speech.languages = ['en-US', 'fr_CA', 'fr_FR'];

    await listenWith(inputIn('fr', const [Locale('en', 'US')]));

    expect(speech.listenedIn, ['fr_CA']);
  });

  test(
    'follows a language picked in the app over the phone language',
    () async {
      speech.languages = ['en-IN', 'hi-IN'];

      await listenWith(inputIn('hi', const [Locale('en', 'IN')]));

      expect(speech.listenedIn, ['hi-IN']);
    },
  );

  test('follows the recogniser when the app follows the phone', () async {
    speech.languages = ['de-DE', 'en-US'];

    await listenWith(inputIn(null, const [Locale('de', 'DE')]));

    expect(speech.listenedIn, [null]);
  });

  test('leaves it to the recogniser when it lacks the language', () async {
    speech.languages = ['en-US'];

    await listenWith(inputIn('hi', const [Locale('hi', 'IN')]));

    expect(speech.listenedIn, [null]);
  });

  test('falls back to the default when the language fails to start', () async {
    speech
      ..languages = ['es-ES']
      ..broken = 'es-ES';
    final input = inputIn('es', const [Locale('es', 'ES')]);

    await listenWith(input);
    await input.cancel();
    await listenWith(input);

    expect(speech.listenedIn, ['es-ES', null, null]);
    expect(speech.listening, isTrue);
  });
}
