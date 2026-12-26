import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  setUpAssistantController();

  test(
    'shows a permission error and never starts when the mic is denied',
    () async {
      input.readiness = SpeechReadiness.permissionDenied;

      await controller.startListening();

      expect(controller.status, VoiceAssistantStatus.error);
      expect(controller.error!.kind, VoiceAssistantErrorKind.permissionDenied);
      expect(controller.error!.message, contains('microphone'));
      expect(input.startCalls, 0);
    },
  );

  test('reports when speech recognition is not available', () async {
    input.readiness = SpeechReadiness.unavailable;

    await controller.startListening();

    expect(controller.error!.kind, VoiceAssistantErrorKind.speechUnavailable);
    expect(input.startCalls, 0);
  });

  test('treats a failing prepare as speech being unavailable', () async {
    input.prepareGate = Completer()..completeError(StateError('boom'));

    await controller.startListening();

    expect(controller.status, VoiceAssistantStatus.error);
    expect(controller.error!.kind, VoiceAssistantErrorKind.speechUnavailable);
  });

  test('fails and releases the mic when the input cannot start', () async {
    input.startError = StateError('recogniser busy');

    await controller.startListening();

    expect(controller.status, VoiceAssistantStatus.error);
    expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
    expect(input.cancelCalls, 1);
  });

  test('reports errors in the app language', () async {
    useLocale('es');
    input.readiness = SpeechReadiness.permissionDenied;

    await controller.startListening();

    expect(
      controller.error!.message,
      'Freelexity necesita acceso al micrófono para oírte.',
    );
  });
}
