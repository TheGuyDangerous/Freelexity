import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/direct/small_talk.dart';

void main() {
  for (final text in [
    'hii',
    'Hello!!',
    'heyyy 👋',
    'thank you so much',
    "What's up?",
    'What is Freelexity?',
    '¡Hola!',
    '¿Cómo estás?',
    'Ça va ?',
    'Merci beaucoup !',
    'नमस्ते',
    'आप कौन हैं?',
    'kaise ho',
  ]) {
    test('"$text" needs no search', () => expect(isSmallTalk(text), isTrue));
  }

  for (final text in [
    '',
    '?',
    'hello kitty',
    'hi res audio',
    'how are you feeling after covid symptoms',
    'thank you next lyrics',
    'who is the prime minister',
    'Nice',
    'who won',
    'hola significado',
    'नमस्ते लंदन',
  ]) {
    test('"$text" is searched', () => expect(isSmallTalk(text), isFalse));
  }
}
