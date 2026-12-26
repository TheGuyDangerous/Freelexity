import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/fake_claude.dart';

Map<String, Object> _model(String id, {bool effort = true}) => {
  'id': id,
  'capabilities': {
    'effort': {'supported': effort},
    'image_input': {'supported': true},
  },
};

void main() {
  test('lists the models that can do what the app asks for', () async {
    final claude = FakeClaude()
      ..body = {
        'data': [
          _model('claude-sonnet-5-5'),
          _model('claude-haiku-4-5-20251001', effort: false),
          {'id': 'claude-unknown', 'capabilities': null},
        ],
      };

    expect(await claude.api.listModels(testClaudeKey), ['claude-sonnet-5-5']);
    final request = claude.requests.single;
    expect(request.method, 'GET');
    expect(request.url.path, '/v1/models');
    expect(request.headers['x-api-key'], testClaudeKey);
  });

  test('uses the built-in list until one is saved', () async {
    SharedPreferences.setMockInitialValues({});
    const models = ClaudeModels();

    expect((await models.load()).first, 'claude-opus-5-5');
    await models.save(['claude-sonnet-5-5']);
    expect(await models.load(), ['claude-sonnet-5-5']);
    await models.save([]);
    expect(await models.load(), ClaudeModels.builtIn);
  });

  test('turns ids into friendly names', () {
    expect(claudeModelName('claude-opus-5-5'), 'Opus 5.5');
    expect(claudeModelName('claude-sonnet-5'), 'Sonnet 5');
    expect(claudeModelName('claude-haiku-4-5-20251001'), 'Haiku 4.5');
    expect(claudeModelName('claude-mythos-preview'), 'Mythos Preview');
  });
}
