import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/answer_model.dart';
import 'package:freelexity/services/llm/answer_models.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/fake_claude.dart';

void main() {
  late Directory dir;
  late AnswerModels models;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    forgetClaudeKey();
    dir = Directory.systemTemp.createTempSync('answer_models');
    models = AnswerModels(modelStore: ModelStore(directory: () async => dir));
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('nothing can be used before anything is set up', () async {
    for (final provider in SummarizationProviderType.values) {
      expect(await models.usable(provider), isEmpty);
    }
    expect(await models.selected(), isNull);
  });

  test('each provider offers its models once it is set up', () async {
    saveClaudeKey();
    SharedPreferences.setMockInitialValues({
      'groqApiKey': 'gsk',
      LlmSettingsStore.serverEndpointKey: 'http://10.0.0.2:1234',
      LlmSettingsStore.serverModelKey: 'qwen',
    });
    File(p.join(dir.path, 'My.gguf')).writeAsStringSync('GGUF');
    final names = <List<String>>[];
    for (final provider in SummarizationProviderType.values) {
      final usable = await models.usable(provider);
      names.add(usable.map((model) => model.name).toList());
    }

    expect(names, [
      ['Opus 5.5', 'Sonnet 5.5', 'Haiku 5.5', 'Fable 5.2'],
      ['Llama 3.3 70B'],
      ['qwen'],
      ['My.gguf'],
    ]);
  });

  test('remembers the chosen model', () async {
    saveClaudeKey();
    const haiku = AnswerModel(
      provider: SummarizationProviderType.claude,
      id: 'claude-haiku-5-5',
      name: 'Haiku 5.5',
    );

    await models.choose(haiku);

    expect((await models.selected())?.name, 'Haiku 5.5');
    expect((await LlmSettingsStore().load()).claudeModel, 'claude-haiku-5-5');
  });

  test('a chosen Claude model needs a key', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
    });

    expect(await models.selected(), isNull);
  });
}
