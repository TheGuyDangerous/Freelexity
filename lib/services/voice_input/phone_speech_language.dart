import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

final _separator = RegExp('[-_]');

Future<String?> findPhoneSpeechLanguage(
  SpeechToText speech,
  List<Locale> phoneLanguages,
) async {
  try {
    final available = [
      for (final locale in await speech.locales()) locale.localeId,
    ];
    for (final wanted in phoneLanguages) {
      final sameLanguage = available.where(
        (id) => id.split(_separator).first == wanted.languageCode,
      );
      if (sameLanguage.isEmpty) continue;
      return sameLanguage.firstWhere(
        (id) => id.split(_separator).last == wanted.countryCode,
        orElse: () => sameLanguage.first,
      );
    }
  } catch (error) {
    debugPrint('Could not look up the speech languages: $error');
  }
  return null;
}
