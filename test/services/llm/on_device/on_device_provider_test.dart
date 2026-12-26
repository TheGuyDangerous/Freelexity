import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/small_model_prompt.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

import '../../../helpers/llm/on_device_phone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OnDevicePhone phone;

  setUp(() async => phone = await OnDevicePhone.create());

  tearDown(() => phone.delete());

  test(
    'summarizes with the selected model and a prompt for small models',
    () async {
      final summary = await phone.provider.summarize(
        content: 'page text',
        query: 'what is gguf',
      );

      expect(summary, 'On-device summary.');
      expect(phone.runtime.loadedPath, phone.modelPath);
      expect(phone.runtime.lastSystem, smallModelInstructions);
      expect(
        phone.runtime.lastUser,
        startsWith('page text\n\nQuestion: what is gguf'),
      );
      expect(phone.runtime.lastGrammar, startsWith('root ::= '));
      expect(phone.runtime.lastMaxTokens, 1100);
    },
  );

  test('complete runs any prompt on the selected model', () async {
    phone.runtime.reply = '<think>hmm</think> 1. Why?';

    final reply = await phone.provider.complete(
      system: 'Suggest questions.',
      user: 'Query: q',
      maxTokens: 160,
    );

    expect(reply, '1. Why?');
    expect(phone.runtime.lastSystem, 'Suggest questions.');
    expect(phone.runtime.lastUser, 'Query: q');
    expect(phone.runtime.lastMaxTokens, 160);
  });

  test('warms up with the prompt every answer starts with', () async {
    await phone.provider.warmUp();

    expect(phone.runtime.loadedPath, phone.modelPath);
    expect(phone.runtime.lastSystem, smallModelInstructions);
  });

  test('shows the words as they come and names the sources', () async {
    phone.runtime.reply = 'Jaguars live in America. Dogs';
    final drafts = <String>[];

    final summary = await phone.provider.summarize(
      content:
          '[1] Dogs (a): Dogs bark.\n[3] Cats (b): Jaguars live in America',
      query: 'q',
      onText: drafts.add,
    );

    expect(drafts, ['Jaguars live in America [3]. Dogs']);
    expect(summary, 'Jaguars live in America [3]. Dogs');
  });

  test('strips reasoning from the reply', () async {
    phone.runtime.reply = '<think>hmm</think>  Answer.';

    expect(await phone.provider.summarize(content: 'c', query: 'q'), 'Answer.');
  });

  test('rejects an empty reply', () async {
    phone.runtime.reply = '   ';

    await expectLater(
      phone.provider.summarize(content: 'c', query: 'q'),
      throwsA(isA<SummarizationException>()),
    );
  });
}
