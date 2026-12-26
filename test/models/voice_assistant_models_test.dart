import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/models/voice_assistant_models.dart';

import '../helpers/l10n.dart';

void main() {
  group('AnswerSource', () {
    test('reads a search result map and writes it back', () {
      final source = AnswerSource.fromSearchResult({
        'title': 'Paris - Wikipedia',
        'url': 'https://www.wikipedia.org/wiki/Paris',
        'description': 'Capital of France',
        'scrapedContent': 'Paris is the capital...',
        'extra': 42,
      });

      expect(source.title, 'Paris - Wikipedia');
      expect(source.snippet, 'Capital of France');
      expect(source.content, 'Paris is the capital...');
      expect(source.host, 'wikipedia.org');
      expect(source.toSearchResult(), {
        'title': 'Paris - Wikipedia',
        'url': 'https://www.wikipedia.org/wiki/Paris',
        'description': 'Capital of France',
        'scrapedContent': 'Paris is the capital...',
      });
    });

    test('copes with missing fields and bad urls', () {
      final source = AnswerSource.fromSearchResult({'url': '::not a url::'});

      expect(source.title, '');
      expect(source.snippet, '');
      expect(source.host, '');
    });
  });

  test('every error kind has a message', () {
    for (final kind in VoiceAssistantErrorKind.values) {
      expect(VoiceAssistantError.defaultMessage(kind), isNotEmpty);
    }
  });

  test('error messages follow the app language', () {
    useLocale('hi');

    expect(
      VoiceAssistantError.defaultMessage(
        VoiceAssistantErrorKind.permissionDenied,
      ),
      'आपकी बात सुनने के लिए Freelexity को माइक्रोफ़ोन की अनुमति चाहिए।',
    );
    for (final kind in VoiceAssistantErrorKind.values) {
      expect(
        VoiceAssistantError.defaultMessage(kind),
        isNot(contains('the')),
        reason: '$kind is still in English',
      );
    }
  });
}
