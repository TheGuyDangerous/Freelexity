import 'dart:convert';

import 'package:freelexity/services/history/search_history.dart';
import 'package:freelexity/utils/constants.dart';

import '../../test/helpers/llm/chosen_model.dart';

const _questions = [
  'Who owns Antarctica?',
  'How fast can a jaguar run?',
  'Why is the sky blue?',
  'Best time to visit Ladakh',
  'What is a black hole?',
  'How do noise cancelling headphones work?',
  'Difference between baking soda and baking powder',
  'How long do sea turtles live?',
];

final Map<String, Object> sampleSettings = {
  ...chosenModel,
  'localServerEndpoint': 'http://127.0.0.1:1',
  AppConstants.kFirstLaunchKey: false,
  'saved_threads': [
    jsonEncode({
      'query': 'Which jaguar is the biggest?',
      'summary': 'The largest jaguars live in the Pantanal in Brazil.',
      'timestamp': DateTime.now().toIso8601String(),
      'path': '/missing/thread.json',
    }),
  ],
  SearchHistory.prefsKey: [
    for (final (index, question) in _questions.indexed)
      jsonEncode({
        'query': question,
        'summary':
            'A short answer that shows how the text looks in the library, '
            'with a second line below the question.',
        'timestamp': DateTime.now()
            .subtract(Duration(hours: 7 * index))
            .toIso8601String(),
      }),
  ],
};
