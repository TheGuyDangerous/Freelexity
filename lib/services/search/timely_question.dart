import '../../utils/words.dart';

const Set<String> _timelyWords = {
  ...{'today', 'tonight', 'now', 'latest', 'news', 'current', 'currently'},
  ...{'live', 'weather', 'forecast', 'price', 'prices', 'rate', 'rates'},
  ...{'score', 'scores', 'yesterday', 'tomorrow', 'recent', 'recently'},
  ...{'week', 'headlines', 'stock', 'stocks', 'breaking', 'last', 'next'},
  ...{'result', 'results', 'temperature', 'traffic', 'dollar', 'bitcoin'},
  ...{'resultados', 'temperatura', 'tráfico', 'dólar'},
  ...{'résultat', 'résultats', 'température', 'trafic'},
  ...{'नतीजे', 'नतीजा', 'रिजल्ट', 'तापमान', 'डॉलर'},
  ...{'hoy', 'ahora', 'noticias', 'actual', 'actualmente', 'clima', 'tiempo'},
  ...{'precio', 'precios', 'ayer', 'mañana', 'vivo', 'resultado', 'semana'},
  ...{'último', 'última', 'últimos', 'últimas', 'próximo', 'próxima'},
  ...{'aujourd', 'maintenant', 'actualité', 'actualités', 'actuel', 'météo'},
  ...{'actuelle', 'actuellement', 'prix', 'hier', 'demain', 'direct', 'cours'},
  ...{'dernier', 'dernière', 'derniers', 'dernières', 'prochain', 'semaine'},
  ...{
    'आज',
    'अभी',
    'अब',
    'कल',
    'ताज\u093C\u093E',
    'ता\u095Bा',
    'ताजा',
    'नवीनतम',
    'मौसम',
  },
  ...{'समाचार', 'खबर', 'ख़बर', 'खबरें', 'लाइव', 'स्कोर', 'भाव', 'कीमत', 'दाम'},
  ...{'aaj', 'abhi', 'kal', 'mausam', 'khabar', 'taaza', 'bhav', 'samachar'},
};

bool isTimely(String query) => wordsOf(query).any(_timelyWords.contains);
