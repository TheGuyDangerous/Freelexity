import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('says it did not catch anything when no words were heard', () async {
    await listen();

    await controller.finishListening();

    expect(controller.status, VoiceAssistantStatus.error);
    expect(controller.error!.kind, VoiceAssistantErrorKind.noSpeech);
    expect(engine.searched, isEmpty);
  });

  test('fails when the final transcription fails', () async {
    await listen();
    input.stopError = const SpeechInputException(
      SpeechInputErrorKind.failed,
      'http 500',
    );

    await controller.finishListening();

    expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
    expect(engine.searched, isEmpty);
  });

  test('asks for API keys when search is not configured', () async {
    engine.searchError = const AnswerEngineNotConfiguredException(
      'Add a Brave API key.',
    );

    await askAndWaitForAnswer('news today');

    expect(controller.status, VoiceAssistantStatus.error);
    expect(controller.error!.kind, VoiceAssistantErrorKind.notConfigured);
    expect(controller.error!.message, 'Add a Brave API key.');
    expect(output.spoken, isEmpty);
  });

  test('says nothing was found when the search is empty', () async {
    engine.sources = [];

    await askAndWaitForAnswer('qwxzv');

    expect(controller.error!.kind, VoiceAssistantErrorKind.noResults);
    expect(engine.summarized, isEmpty);
    expect(output.spoken, isEmpty);
  });

  test('reports a failed search', () async {
    engine.searchError = Exception('offline');

    await askAndWaitForAnswer('news today');

    expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
    expect(controller.answer, isNull);
  });

  test('shows why the search failed', () async {
    engine.searchError = const AnswerEngineException(
      'Google wants a full browser. Try again later or use Brave.',
    );

    await askAndWaitForAnswer('news today');

    expect(controller.status, VoiceAssistantStatus.error);
    expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
    expect(
      controller.error!.message,
      'Google wants a full browser. Try again later or use Brave.',
    );
    expect(engine.summarized, isEmpty);
  });
}
