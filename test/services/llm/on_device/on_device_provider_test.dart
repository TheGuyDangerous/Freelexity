import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/on_device_prompt.dart';
import 'package:freelexity/services/llm/on_device/on_device_provider.dart';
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
      expect(phone.runtime.lastSystem, onDeviceSystemPrompt());
      expect(phone.runtime.lastUser, 'page text\nQuestion: what is gguf');
      expect(phone.runtime.lastMaxTokens, 300);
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
    expect(phone.runtime.lastSystem, onDeviceSystemPrompt());
  });

  test('shows the words as they come and names the sources', () async {
    phone.runtime.reply = 'Jaguars live in America.';
    final drafts = <String>[];

    final summary = await phone.provider.summarize(
      content:
          '[1] Dogs (a): Dogs bark.\n[3] Cats (b): Jaguars live in America',
      query: 'q',
      onText: drafts.add,
    );

    expect(drafts, ['Jaguars live in America.']);
    expect(summary, 'Jaguars live in America [3].');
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

  test('id names the model file so each model has its own cache', () {
    expect(phone.provider.id, 'device:Llama-3.2-1B-Instruct-Q4_K_M.gguf');
    expect(
      OnDeviceProvider(modelPath: null, host: phone.host).id,
      'device:none',
    );
    expect(
      OnDeviceProvider(
        modelPath: phone.modelPath,
        fingerprint: '4-1',
        host: phone.host,
      ).id,
      'device:Llama-3.2-1B-Instruct-Q4_K_M.gguf@4-1',
    );
  });
}
