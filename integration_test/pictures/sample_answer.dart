import 'package:freelexity/services/llm/prompt/cut_off_answer.dart';

final Map<String, dynamic> sampleAnswer = {
  'query': 'How fast can a jaguar run?',
  'model': 'llava:7b',
  'summary': withCutOffMark(sampleText),
  'searchResults': sampleSources,
  'images': [
    for (var i = 0; i < 5; i++)
      {'url': 'http://127.0.0.1:1/$i.png', 'websiteName': 'example.com'},
  ],
  'relatedQuestions': const [
    'What does a jaguar eat?',
    'Is a jaguar faster than a leopard?',
    'Where do jaguars live today, and how many are left?',
    'Can jaguars swim?',
  ],
};

const List<Map<String, dynamic>> sampleSources = [
  {
    'title': 'Jaguar, the largest cat of the Americas and its habitat',
    'url': 'https://example.com/jaguar',
    'scrapedContent':
        'The jaguar is a large cat species and the only living member of its '
        'genus native to the Americas. It is a strong swimmer and lives mostly '
        'near rivers and in dense forests.',
  },
  {
    'title': 'How fast is a jaguar?',
    'url': 'https://animals.example.org/speed',
    'description': 'Top speeds of the big cats compared.',
  },
];

const String sampleText = '''
A jaguar reaches about **80 km/h**, but only over a short distance. [1]

## Compared with other cats
- **Cheetah**: up to 110 km/h on open ground
- **Leopard**: about 58 km/h, and a better climber [2]
- **Lion**: about 74 km/h for a few seconds

## Why it does not run far
Jaguars hunt from cover. They walk close to their prey, then jump on it with one short burst. Their legs are short and strong, which helps them climb and swim, but costs them speed over a long distance. [1]

A jaguar can swim across wide rivers, and it often hunts in the water. Fish, turtles and small caimans are part of its food.

## In numbers
A grown male weighs between 56 and 96 kg. The bite is the strongest of all big cats for its size, strong enough to break the shell of a turtle. [2]
''';
