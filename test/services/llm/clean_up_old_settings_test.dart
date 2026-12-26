import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/answer_models.dart';
import 'package:freelexity/services/llm/clean_up_old_settings.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/chosen_model.dart';
import '../../helpers/llm/fake_claude.dart';

void main() {
  late Directory dir;
  late AnswerModels models;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('clean_up');
    models = AnswerModels(modelStore: ModelStore(directory: () async => dir));
  });

  tearDown(() => dir.deleteSync(recursive: true));

  void addModel(String name) =>
      File(p.join(dir.path, name)).writeAsStringSync('GGUF');

  Future<SharedPreferences> cleanUp([Map<String, Object> old = const {}]) {
    SharedPreferences.setMockInitialValues(old);
    return cleanUpOldSettings(answerModels: models)
        .then((_) => SharedPreferences.getInstance());
  }

  const old = {
    'groqApiKey': 'gsk_old',
    'useWhisperModel': true,
    'summarizationProvider': 'groq',
  };

  test('forgets the old key, switch and provider', () async {
    final prefs = await cleanUp(old);

    expect(prefs.getKeys(), isEmpty);
    expect(await models.selected(), isNull);
  });

  test('takes a model on this phone before Claude', () async {
    addModel('My.gguf');
    saveClaudeKey();
    await cleanUp(old);

    expect((await models.selected())?.name, 'My.gguf');
  });

  test('keeps the model on this phone that was picked last', () async {
    addModel('A.gguf');
    addModel('B.gguf');
    await cleanUp({...old, LlmSettingsStore.onDeviceModelKey: 'B.gguf'});

    expect((await models.selected())?.name, 'B.gguf');
  });

  test('takes Claude when only its key is saved', () async {
    saveClaudeKey();
    await cleanUp({'groqApiKey': 'gsk_old'});

    expect((await models.selected())?.name, 'Opus 5.5');
  });

  test('the app still starts when the models cannot be read', () async {
    models = AnswerModels(
      modelStore: ModelStore(
        directory: () async => throw const FileSystemException('no folder'),
      ),
    );
    final prefs = await cleanUp(old);

    expect(prefs.getKeys(), isEmpty);
  });

  test('leaves another choice alone', () async {
    addModel('My.gguf');
    await cleanUp({...chosenModel, 'groqApiKey': 'gsk_old'});

    expect((await models.selected())?.name, 'llava:7b');
  });
}
