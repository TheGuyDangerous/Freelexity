import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

class RecognizerLanguage {
  static final _separator = RegExp('[-_]');

  final SpeechToText _speech;
  final String? Function()? _appLanguage;
  final List<Locale> Function() _phoneLocales;
  final Set<String> _unusable = {};
  String? _localeId;

  RecognizerLanguage(
    this._speech,
    this._appLanguage,
    List<Locale> Function()? phoneLocales,
  ) : _phoneLocales =
          phoneLocales ?? (() => PlatformDispatcher.instance.locales);

  String? get localeId => _localeId;

  Future<void> find() async => _localeId = await _bestMatch();

  void giveUp() {
    _unusable.add(_localeId!);
    _localeId = null;
  }

  Future<String?> _bestMatch() async {
    final picked = _appLanguage?.call();
    if (picked == null) return null;
    try {
      final language = _languageOf(picked);
      final available = await _localesFor(language);
      if (available.isEmpty) return null;
      for (final phone in _phoneLocales()) {
        if (phone.languageCode != language) continue;
        for (final id in available) {
          if (_countryOf(id) == phone.countryCode) return id;
        }
      }
      return available.first;
    } catch (error) {
      debugPrint('Could not look up the speech languages: $error');
      return null;
    }
  }

  Future<List<String>> _localesFor(String language) async => [
    for (final locale in await _speech.locales())
      if (_languageOf(locale.localeId) == language &&
          !_unusable.contains(locale.localeId))
        locale.localeId,
  ];

  String _languageOf(String id) => id.split(_separator).first.toLowerCase();

  String _countryOf(String id) => id.split(_separator).last.toUpperCase();
}
