import '../../../utils/search_language.dart';
import '../summarization_provider.dart';

const int _longestSource = 300;

const String _instructions = '''
You answer questions from search results.
- Use only what the results say. Never add anything you know yourself.
- Start with the answer. Write one to four short sentences.
- If the results say only a part of the answer, give that part.
- If they say nothing about it, say so and stop.

Example
[1] Mount Fuji (example.com): Mount Fuji is 3,776 m high.
[2] Visit Fuji (example.org): The climbing season runs from July to September.
Question: how high is mount fuji and when can I climb it
Answer: Mount Fuji is 3,776 m high. You can climb it from July to September.
Question: who climbed mount fuji first
Answer: The search results do not say who climbed it first.
''';

String onDeviceSystemPrompt() =>
    '$_instructions\n'
    '${SummarizationPrompt.languageInstruction(SearchLanguage.code())}';

String onDevicePrompt({required String query, required String content}) {
  final sources = content
      .split('\n')
      .map(
        (line) => line.length > _longestSource
            ? line.substring(0, _longestSource)
            : line,
      );
  return '${sources.join('\n')}\nQuestion: $query';
}
