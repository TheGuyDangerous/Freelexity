import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/thread_section.dart';
import 'package:freelexity/screens/thread/continued_answer.dart';
import 'package:freelexity/services/llm/on_device/model_writer.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/continuing_provider.dart';

void main() {
  late ThreadSection section;
  late List<String?> seen;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    section = ThreadSection(query: 'q', summary: 'One. …');
    seen = [];
  });

  Future<void> goOn(ProviderFactory createProvider) => continueAnswer(
    section,
    summarizer: Summarizer(createProvider: createProvider),
    update: (change) {
      change();
      seen.add('${section.summary} ${section.isAnswered}');
      expect(section.toJson()['summary'], isNotNull);
    },
  );

  test('shows the rest while it is written', () async {
    await goOn((_) async => ContinuingProvider());

    expect(seen, ['One. … false', 'One. Two. false', 'One. Two. Three. true']);
  });

  test('shows the rest at once when the setting asks for it', () async {
    SharedPreferences.setMockInitialValues({'writeAnswerLive': false});

    await goOn((_) async => ContinuingProvider());

    expect(seen, ['One. … false', 'One. Two. Three. true']);
  });

  test('keeps what there is and says why the model failed', () async {
    await goOn((_) async => throw const SummarizationException('off'));

    expect(section.summary, 'One. …');
    expect(section.isAnswered, isTrue);
    expect(section.problem, 'off');
  });

  test('a new question that stops it is no problem', () async {
    await goOn((_) async => throw const AnswerStoppedException());

    expect(section.summary, 'One. …');
    expect(section.problem, isNull);
  });
}
