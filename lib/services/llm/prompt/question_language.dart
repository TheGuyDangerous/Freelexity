import '../../../utils/search_language.dart';
import '../../../utils/words.dart';

const String hinglish = 'Hinglish (Hindi written in Latin letters)';

const Map<String, Set<String>> _commonWords = {
  'English': {
    ...{'the', 'is', 'are', 'was', 'were', 'does', 'did', 'do', 'can', 'and'},
    ...{'how', 'what', 'why', 'who', 'when', 'where', 'which', 'should'},
    ...{'of', 'in', 'to', 'for', 'with', 'between', 'my', 'best', 'work'},
  },
  hinglish: {
    ...{'kya', 'kaise', 'kaisa', 'kyu', 'kyun', 'kyon', 'kab', 'kahan', 'kaun'},
    ...{'kitna', 'kitne', 'kitni', 'kisne', 'kiska', 'konsa', 'kaunsa'},
    ...{'hai', 'hain', 'tha', 'thi', 'hota', 'hoti', 'karna', 'karne', 'karta'},
    ...{'ka', 'ki', 'ke', 'ko', 'se', 'mein', 'aur', 'nahi', 'liye', 'batao'},
  },
  'Spanish': {
    ...{'qué', 'cómo', 'por', 'cuál', 'cuándo', 'dónde', 'quién', 'cuánto'},
    ...{'el', 'la', 'los', 'las', 'un', 'una', 'es', 'son', 'del', 'para'},
    ...{'y', 'en', 'de', 'entre', 'mejor', 'funciona', 'hacer', 'que', 'como'},
  },
  'French': {
    ...{'quoi', 'quel', 'quelle', 'quels', 'comment', 'pourquoi', 'quand'},
    ...{'où', 'qui', 'combien', 'est', 'sont', 'le', 'la', 'les', 'des', 'un'},
    ...{'et', 'en', 'de', 'du', 'entre', 'pour', 'une', 'fait', 'on', 'que'},
  },
};

final RegExp _devanagari = RegExp(r'\p{Script=Devanagari}', unicode: true);

bool isHindi(String text) => _devanagari.hasMatch(text);

String languageOf(String question) {
  if (isHindi(question)) return 'Hindi';
  final words = wordsOf(question);
  var language = appLanguage();
  var most = _count(words, language);
  for (final name in _commonWords.keys) {
    final count = _count(words, name);
    if (count <= most) continue;
    language = name;
    most = count;
  }
  return language;
}

String answerLanguage(String text) {
  final language = languageOf(text);
  return language == hinglish ? 'English' : language;
}

bool isCommonWord(String word) =>
    _commonWords.values.any((words) => words.contains(word));

int _count(List<String> words, String language) =>
    words.where((_commonWords[language] ?? const {}).contains).length;

String appLanguage() => switch (SearchLanguage.code()) {
  'es' => 'Spanish',
  'fr' => 'French',
  'hi' => 'Hindi',
  _ => 'English',
};
