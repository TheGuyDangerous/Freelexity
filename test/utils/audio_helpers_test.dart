import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:freelexity/utils/audio_helpers.dart';

import '../helpers/l10n.dart';

/// A text-to-speech engine that records the settings it is given and has
/// a voice for every language but those in [missing].
class FakeFlutterTts extends Fake implements FlutterTts {
  FakeFlutterTts({this.missing = const {}});

  final Set<String> missing;
  final calls = <String>[];

  @override
  Future<dynamic> setLanguage(String language) async {
    calls.add('language $language');
    return missing.contains(language) ? 0 : 1;
  }

  @override
  Future<dynamic> setPitch(double pitch) async => calls.add('pitch $pitch');

  @override
  Future<dynamic> setSpeechRate(double rate) async => calls.add('rate $rate');

  @override
  Future<dynamic> setIosAudioCategory(
    IosTextToSpeechAudioCategory category,
    List<IosTextToSpeechAudioCategoryOptions> options, [
    IosTextToSpeechAudioMode mode = IosTextToSpeechAudioMode.defaultMode,
  ]) async {
    calls.add(
      '${category.name} ${options.map((option) => option.name).join(' ')}',
    );
  }

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async =>
      calls.add('speak $text');
}

void main() {
  group('initializeTts', () {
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
  });

  group('speakAloud', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('is heard in silent mode on iOS and gives the music back', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final tts = FakeFlutterTts();

      await speakAloud(tts, 'Hello');
      await speakAloud(tts, 'Again');

      const category =
          'playback duckOthers interruptSpokenAudioAndMixWithOthers';
      expect(tts.calls, [category, 'speak Hello', category, 'speak Again']);
    });

    test('only speaks on Android', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final tts = FakeFlutterTts();

      await speakAloud(tts, 'Hello');

      expect(tts.calls, ['speak Hello']);
    });
  });
}
