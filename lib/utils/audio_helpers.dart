import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/l10n.dart';

const String fallbackTtsLanguage = 'en-US';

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

Future<void> initializeTts(
  FlutterTts flutterTts, {
  AppLocalizations? strings,
}) async {
  final language = ttsLanguageFor(strings ?? L10n.current);
  final result = await flutterTts.setLanguage(language);
  if (result != 1 && language != fallbackTtsLanguage) {
    await flutterTts.setLanguage(fallbackTtsLanguage);
  }
  await flutterTts.setPitch(1.0);
  await flutterTts.setSpeechRate(0.5);
}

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
