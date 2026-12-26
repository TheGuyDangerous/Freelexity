import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/thread_section.dart';
import 'package:freelexity/screens/thread/continued_answer.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/continuing_provider.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('shows the rest while it is written', () async {
    final section = ThreadSection(query: 'q', summary: 'One. …');
    final seen = <String>[];

    await continueAnswer(
      section,
      summarizer: Summarizer(createProvider: (_) async => ContinuingProvider()),
      update: (change) {
        change();
        seen.add('${section.summary} ${section.isAnswered}');
      },
    );

    expect(seen, ['One. … false', 'One. Two. false', 'One. Two. true']);
  });

  test('keeps what there is when the model fails', () async {
    final section = ThreadSection(query: 'q', summary: 'One. …');

    await continueAnswer(
      section,
      summarizer: Summarizer(
        createProvider: (_) async => throw const SummarizationException('off'),
      ),
      update: (change) => change(),
    );

    expect(section.summary, 'One. …');
    expect(section.isAnswered, isTrue);
  });
}
