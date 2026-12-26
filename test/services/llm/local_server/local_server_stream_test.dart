import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/search/json_replies.dart';

void main() {
  http.Response stream(List<String> lines) => http.Response.bytes(
    utf8.encode(lines.map((line) => 'data: $line\n\n').join()),
    200,
    headers: {'content-type': 'text/event-stream'},
  );

  String piece(String text) => jsonEncode({
    'choices': [
      {
        'delta': {'content': text},
      },
    ],
  });

  Future<String> ask(http.Response reply, List<String> drafts) =>
      LocalServerProvider(
        endpoint: 'http://192.168.1.5:11434',
        model: 'm',
        client: replyingClient(reply),
      ).summarize(content: 'c', query: 'q', onText: drafts.add);

  test('shows the answer while the server writes it', () async {
    final drafts = <String>[];
    final reply = stream([
      '{"choices":[{"delta":{"role":"assistant"}}]}',
      piece('नमस्ते '),
      piece('you'),
      '[DONE]',
    ]);

    expect(await ask(reply, drafts), 'नमस्ते you');
    expect(drafts, ['नमस्ते ', 'नमस्ते you']);
  });

  test('a server that does not stream still answers', () async {
    final drafts = <String>[];
    expect(await ask(chatReply('All at once.'), drafts), 'All at once.');
    expect(drafts, isEmpty);
  });

  test('an answer that got too long ends with a whole sentence', () async {
    final reply = stream([
      piece('It is a cat. It ru'),
      '{"choices":[{"delta":{},"finish_reason":"length"}]}',
      '[DONE]',
    ]);

    expect(await ask(reply, []), 'It is a cat. …');
  });

  test('an error in the middle is told', () async {
    final reply = stream([
      piece('Half'),
      '{"error":{"message":"out of memory"}}',
    ]);

    await expectLater(
      ask(reply, []),
      throwsA(
        isA<SummarizationException>().having(
          (e) => e.message,
          'message',
          contains('out of memory'),
        ),
      ),
    );
  });

  test('a broken stream is told', () async {
    await expectLater(
      ask(stream(['{oops']), []),
      throwsA(isA<SummarizationException>()),
    );
  });
}
