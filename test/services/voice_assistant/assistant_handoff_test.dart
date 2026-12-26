import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/assistant_handoff.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

void main() {
  const answer = VoiceAnswer(
    query: 'capital of France',
    summary: '**Paris** is the capital.',
    spokenText: 'Paris is the capital.',
    sources: [
      AnswerSource(
        title: 'Paris',
        url: 'https://en.wikipedia.org/wiki/Paris',
        snippet: 'The capital of France.',
        content: 'Paris is the capital and largest city of France.',
      ),
    ],
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('hands an answer over once', () async {
    await const AssistantHandoff().save(answer);

    final taken = await const AssistantHandoff().take();

    expect(taken!.query, answer.query);
    expect(taken.summary, answer.summary);
    expect(taken.spokenText, answer.spokenText);
    expect(
      taken.sources.single.toSearchResult(),
      answer.sources.single.toSearchResult(),
    );
    expect(await const AssistantHandoff().take(), isNull);
  });

  test('reads an answer the overlay engine wrote meanwhile', () async {
    // The app's engine has its preferences loaded already...
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AssistantHandoff.prefsKey), isNull);
    // ...when the overlay's engine writes the answer to the store.
    await SharedPreferencesStorePlatform.instance.setValue(
      'String',
      'flutter.${AssistantHandoff.prefsKey}',
      jsonEncode({
        'query': 'jaguar speed',
        'summary': 'About 80 km/h.',
        'sources': <Object>[],
        'savedAt': DateTime.now().millisecondsSinceEpoch,
      }),
    );

    expect((await const AssistantHandoff().take())!.query, 'jaguar speed');
  });

  test('forgets an answer the app was not opened for in time', () async {
    var now = DateTime(2026, 12, 26, 9);
    final handoff = AssistantHandoff(clock: () => now);
    await handoff.save(answer);

    now = now.add(const Duration(minutes: 11));

    expect(await handoff.take(), isNull);
    expect(await handoff.take(), isNull, reason: 'and drops it');
  });

  test('ignores a damaged entry', () async {
    SharedPreferences.setMockInitialValues({
      AssistantHandoff.prefsKey: '{"query": 3',
    });

    expect(await const AssistantHandoff().take(), isNull);
  });

  test('clear drops a waiting answer', () async {
    await const AssistantHandoff().save(answer);

    await const AssistantHandoff().clear();

    expect(await const AssistantHandoff().take(), isNull);
  });
}
