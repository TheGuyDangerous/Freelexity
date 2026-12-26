import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/photo/query/image_query_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/fake_claude.dart';
import '../../../helpers/photo/image_query.dart';

void main() {
  late FakeClaude claude;
  late ImageQueryService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
    });
    saveClaudeKey();
    claude = FakeClaude()..events = claudeEvents(['"Eiffel Tower"']);
    service = ImageQueryService(client: claude.client);
  });

  test('Claude reads the photo', () async {
    expect(await service.canDescribe(), isTrue);
    expect(await service.describe(photoBytes), 'Eiffel Tower');

    expect(claude.sent['model'], 'claude-opus-5-5');
    final message = sentContent(claude);
    expect(message.first, {
      'type': 'image',
      'source': {
        'type': 'base64',
        'media_type': 'image/jpeg',
        'data': base64Encode(photoBytes),
      },
    });
    expect(message.last['type'], 'text');
  });

  test('stays unused while a model on this phone is chosen', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });

    expect(await service.canDescribe(), isFalse);
    expect(claude.requests, isEmpty);
  });

  test('Claude problems are told in plain words', () async {
    claude
      ..status = 402
      ..body = claudeError('billing_error');

    await expectQueryError(service, contains('no credit left'));
  });

  test('without the key nothing can read a photo', () async {
    forgetClaudeKey();

    expect(await service.canDescribe(), isFalse);
  });
}

List<Map<String, dynamic>> sentContent(FakeClaude claude) {
  final messages = claude.sent['messages'] as List<dynamic>;
  final message = messages.single as Map<String, dynamic>;
  return (message['content'] as List<dynamic>).cast<Map<String, dynamic>>();
}
