import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/chat_completion.dart';

void main() {
  group('chatCompletionContent', () {
    test('reads the content of the first choice', () {
      final response = jsonDecode('''
        {"choices": [
          {"message": {"role": "assistant", "content": "first"}},
          {"message": {"role": "assistant", "content": "second"}}
        ]}''');

      expect(chatCompletionContent(response), 'first');
    });

    test('returns null when the message has no content', () {
      expect(
        chatCompletionContent({
          'choices': [
            {'message': <String, dynamic>{}},
          ],
        }),
        isNull,
      );
    });

    test('returns content that is not a string as it is', () {
      expect(
        chatCompletionContent({
          'choices': [
            {
              'message': {'content': 42},
            },
          ],
        }),
        42,
      );
    });

    test('throws a FormatException for anything else', () {
      for (final response in <Object?>[
        null,
        'text',
        <dynamic>[],
        <String, dynamic>{},
        {'choices': <dynamic>[]},
        {'choices': 'none'},
        {
          'choices': ['text'],
        },
        {
          'choices': [<String, dynamic>{}],
        },
        {
          'choices': [
            {'message': 'text'},
          ],
        },
      ]) {
        expect(
          () => chatCompletionContent(response),
          throwsFormatException,
          reason: '$response',
        );
      }
    });
  });
}
