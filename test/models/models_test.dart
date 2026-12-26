import 'package:flutter_test/flutter_test.dart';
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
}
