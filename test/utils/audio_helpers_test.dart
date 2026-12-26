import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/audio_helpers.dart';

import '../helpers/speech/fake_flutter_tts.dart';
import '../helpers/l10n/l10n.dart';

void main() {
  test('sets US English at normal pitch and half speed', () async {
    final tts = FakeFlutterTts();

    await initializeTts(tts);

    expect(tts.calls, ['language en-US', 'pitch 1.0', 'rate 0.5']);
  });

  test('reads in the app language', () async {
    for (final (language, voice) in [
      ('es', 'es-ES'),
      ('fr', 'fr-FR'),
      ('hi', 'hi-IN'),
    ]) {
      final tts = FakeFlutterTts();

      await initializeTts(tts, strings: stringsFor(language));

      expect(tts.calls.first, 'language $voice', reason: language);
    }
  });

  test('follows L10n.current when no strings are given', () async {
    useLocale('fr');
    final tts = FakeFlutterTts();

    await initializeTts(tts);

    expect(tts.calls.first, 'language fr-FR');
  });

  test('falls back to US English when the phone has no such voice', () async {
    final tts = FakeFlutterTts(missing: {'hi-IN'});

    await initializeTts(tts, strings: stringsFor('hi'));

    expect(tts.calls, [
      'language hi-IN',
      'language en-US',
      'pitch 1.0',
      'rate 0.5',
    ]);
  });
}
