import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/l10n.dart';

/// The voice used when the phone has none for the app's language.
const String fallbackTtsLanguage = 'en-US';

/// The text-to-speech language for [strings]' language, in the region whose
/// voice phones ship most often.
String ttsLanguageFor(AppLocalizations strings) {
  switch (strings.localeName) {
    case 'es':
      return 'es-ES';
    case 'fr':
      return 'fr-FR';
    case 'hi':
      return 'hi-IN';
    default:
      return fallbackTtsLanguage;
  }
}

/// Sets the voice up to read answers in the app's language ([strings], or
/// [L10n.current]), falling back to US English when the phone has no voice
/// for it.
Future<void> initializeTts(
  FlutterTts flutterTts, {
  AppLocalizations? strings,
}) async {
  final language = ttsLanguageFor(strings ?? L10n.current);
  // flutter_tts answers 1 when the engine has the language.
  final result = await flutterTts.setLanguage(language);
  if (result != 1 && language != fallbackTtsLanguage) {
    await flutterTts.setLanguage(fallbackTtsLanguage);
  }
  await flutterTts.setPitch(1.0);
  await flutterTts.setSpeechRate(0.5);
}

/// Reads [text] aloud.
///
/// Without a category of its own, iOS mutes the voice when the phone is in
/// silent mode, and stops the music of other apps for good. This one is heard,
/// and only turns the music down until the voice is done. It is set every
/// time, because voice input changes it.
Future<void> speakAloud(FlutterTts flutterTts, String text) async {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    await flutterTts.setIosAudioCategory(
      IosTextToSpeechAudioCategory.playback,
      [
        IosTextToSpeechAudioCategoryOptions.duckOthers,
        IosTextToSpeechAudioCategoryOptions
            .interruptSpokenAudioAndMixWithOthers,
      ],
      IosTextToSpeechAudioMode.spokenAudio,
    );
  }
  await flutterTts.speak(text);
}
