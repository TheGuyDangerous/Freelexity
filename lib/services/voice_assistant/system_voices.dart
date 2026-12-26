import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// A text-to-speech voice installed on the phone.
@immutable
class SystemVoice {
  const SystemVoice({required this.name, required this.locale});

  final String name;

  /// As the engine reports it, for example `es-ES`.
  final String locale;

  @override
  bool operator ==(Object other) =>
      other is SystemVoice && other.name == name && other.locale == locale;

  @override
  int get hashCode => Object.hash(name, locale);

  @override
  String toString() => '$name ($locale)';
}

/// Lists the phone's text-to-speech voices for a language.
class SystemVoices {
  SystemVoices({this._tts});

  FlutterTts? _tts;

  /// The voices for [languageCode] (such as `fr`), sorted by locale and
  /// name, or an empty list when the engine lists none.
  Future<List<SystemVoice>> forLanguage(String languageCode) async {
    final Object? raw;
    try {
      raw = await (_tts ??= FlutterTts()).getVoices;
    } catch (e) {
      debugPrint('Could not list the voices: $e');
      return const [];
    }
    if (raw is! List) return const [];
    final language = languageCode.toLowerCase();
    final voices =
        <SystemVoice>{
          for (final item in raw)
            if (item
                case {'name': final String name, 'locale': final String locale}
                when locale.toLowerCase().split(RegExp('[-_]')).first ==
                    language)
              SystemVoice(name: name, locale: locale),
        }.toList()..sort((a, b) {
          final byLocale = a.locale.compareTo(b.locale);
          return byLocale != 0 ? byLocale : a.name.compareTo(b.name);
        });
    return voices;
  }
}
