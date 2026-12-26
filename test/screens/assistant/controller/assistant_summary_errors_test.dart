import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('shows why the summary failed', () async {
    engine.summarizeError = const AnswerEngineException(
      'Claude is rate limiting requests.',
    );

    await askAndWaitForAnswer('news today');

    expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
    expect(controller.error!.message, 'Claude is rate limiting requests.');
    expect(output.spoken, isEmpty);
  });

  test('reports a failed summary', () async {
    engine.summarizeError = Exception('429');

    await askAndWaitForAnswer('news today');

    expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
    expect(output.spoken, isEmpty);
  });

  test('reports a missing model as not configured', () async {
    engine.summarizeError = const AnswerEngineNotConfiguredException(
      'Choose a model.',
    );

    await askAndWaitForAnswer('news today');

    expect(controller.error!.kind, VoiceAssistantErrorKind.notConfigured);
  });

  test('treats an empty summary as a failure', () async {
    engine.summary = '  ';

    await askAndWaitForAnswer('news today');

    expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
  });
}
