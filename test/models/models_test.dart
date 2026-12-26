import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/models/disambiguation_option_model.dart';
import 'package:freelexity/models/search_suggestion.dart';

void main() {
  test('SearchSuggestion keeps its text and emoji', () {
    const suggestion = SearchSuggestion(
      text: 'Best pizza near me',
      emoji: '🍕',
    );
    expect(suggestion.text, 'Best pizza near me');
    expect(suggestion.emoji, '🍕');
  });

  test('AmbiguityDetectionResult keeps the detector output', () {
    const result = AmbiguityDetectionResult(
      isAmbiguous: true,
      confidenceScore: 0.82,
      ambiguityType: 'entity',
      originalQuery: 'jaguar speed',
    );
    expect(result.isAmbiguous, isTrue);
    expect(result.confidenceScore, closeTo(0.82, 1e-9));
    expect(result.ambiguityType, 'entity');
    expect(result.originalQuery, 'jaguar speed');
  });

  test('DisambiguationOption carries the enhanced query', () {
    const option = DisambiguationOption(
      id: 'animal',
      displayText: 'Jaguar (animal)',
      description: 'The big cat',
      context: 'wildlife',
      enhancedQuery: 'jaguar animal top speed',
    );
    expect(option.enhancedQuery, 'jaguar animal top speed');
    expect(option.displayText, contains('animal'));
  });
}
