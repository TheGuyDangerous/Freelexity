import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

@immutable
class SystemVoice {
  const SystemVoice({required this.name, required this.locale});

  final String name;

  final String locale;

  @override
  bool operator ==(Object other) =>
      other is SystemVoice && other.name == name && other.locale == locale;

  @override
  int get hashCode => Object.hash(name, locale);

  @override
  String toString() => '$name ($locale)';
}

class SystemVoices {
  SystemVoices({this._tts});

  FlutterTts? _tts;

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
