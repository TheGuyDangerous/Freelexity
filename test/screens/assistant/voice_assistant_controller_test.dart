import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/voice_assistant_controller.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/speech_input.dart';

import '../../helpers/l10n.dart';
import '../../helpers/voice_assistant_fakes.dart';

void main() {
  late FakeSpeechInput input;
  late FakeAnswerEngine engine;
  late FakeSpeechOutput output;
  late VoiceAssistantController controller;
  late List<VoiceAssistantStatus> seen;

  setUp(() {
    input = FakeSpeechInput();
    engine = FakeAnswerEngine();
    output = FakeSpeechOutput();
    controller = VoiceAssistantController(
      speechInput: input,
      answerEngine: engine,
      speechOutput: output,
    );
    seen = [];
    controller.addListener(() {
      if (seen.isEmpty || seen.last != controller.status) {
        seen.add(controller.status);
      }
    });
  });

  tearDown(() {
    output.finish();
  });

  Future<void> listen() async {
    await controller.startListening();
    expect(controller.status, VoiceAssistantStatus.listening);
  }

  /// Listens, hears [words] and lets the pipeline run up to the point where
  /// the answer is being spoken (or the run failed). The fake voice keeps
  /// talking until the test calls `output.finish()`.
  Future<void> askAndWaitForAnswer(String words) async {
    await listen();
    input.say(words);
    input.finalWords = words;
    unawaited(controller.finishListening());
    await pumpEventQueue();
  }

  group('starting', () {
    test('starts idle with nothing to show', () {
      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.transcript, isEmpty);
      expect(controller.level, 0);
      expect(controller.answer, isNull);
      expect(controller.error, isNull);
      expect(controller.processingStep, isNull);
    });

    test('opens the microphone once permission is there', () async {
      await controller.startListening();

      expect(controller.status, VoiceAssistantStatus.listening);
      expect(input.prepareCalls, 1);
      expect(input.startCalls, 1);
      expect(seen, [VoiceAssistantStatus.idle, VoiceAssistantStatus.listening]);
    });

    test(
      'shows a permission error and never starts when the mic is denied',
      () async {
        input.readiness = SpeechReadiness.permissionDenied;

        await controller.startListening();

        expect(controller.status, VoiceAssistantStatus.error);
        expect(
          controller.error!.kind,
          VoiceAssistantErrorKind.permissionDenied,
        );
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

    test('ignores a second start while already listening', () async {
      await listen();
      await controller.startListening();

      expect(input.prepareCalls, 1);
      expect(input.startCalls, 1);
    });

    test('ignores a second start while the permission prompt is up', () async {
      input.prepareGate = Completer();
      final first = controller.startListening();
      await controller.startListening();
      input.prepareGate!.complete(SpeechReadiness.ready);
      await first;

      expect(input.prepareCalls, 1);
      expect(input.startCalls, 1);
    });
  });

  group('listening', () {
    test('shows partial words as they are recognised', () async {
      await listen();
      var notified = 0;
      controller.addListener(() => notified++);

      input.say('what is');
      expect(controller.transcript, 'what is');
      input.say('what is the capital of France');
      expect(controller.transcript, 'what is the capital of France');
      expect(notified, 2);
    });

    test('keeps the level between 0 and 1', () async {
      await listen();

      input.level(0.4);
      expect(controller.level, closeTo(0.4, 1e-9));
      input.level(1.7);
      expect(controller.level, 1.0);
      input.level(-0.3);
      expect(controller.level, 0.0);
      input.level(double.nan);
      expect(controller.level, 0.0);
    });
  });

  group('answering', () {
    test('runs listen -> search -> summarise -> speak -> idle', () async {
      await askAndWaitForAnswer('capital of France');

      expect(seen, [
        VoiceAssistantStatus.idle,
        VoiceAssistantStatus.listening,
        VoiceAssistantStatus.processing,
        VoiceAssistantStatus.responding,
      ]);
      expect(engine.searched, ['capital of France']);
      expect(engine.summarized, ['capital of France']);
      expect(controller.answer!.query, 'capital of France');
      expect(controller.answer!.summary, '**Paris** is the capital of France.');
      expect(controller.answer!.sources.single.host, 'en.wikipedia.org');
      // The markdown is not read out loud.
      expect(output.spoken, ['Paris is the capital of France.']);
      expect(controller.level, 0);

      output.finish();
      await pumpEventQueue();

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.answer, isNotNull, reason: 'the card stays up');
      expect(controller.transcript, 'capital of France');
    });

    test(
      'goes through transcribing, searching and summarising in order',
      () async {
        final steps = <ProcessingStep?>[];
        controller.addListener(() {
          if (controller.status == VoiceAssistantStatus.processing &&
              (steps.isEmpty || steps.last != controller.processingStep)) {
            steps.add(controller.processingStep);
          }
        });
        engine.searchGate = Completer();
        engine.summarizeGate = Completer();
        input.stopGate = Completer();
        await listen();

        final finishing = controller.finishListening();
        expect(controller.status, VoiceAssistantStatus.processing);
        expect(controller.processingStep, ProcessingStep.transcribing);

        input.stopGate!.complete('weather in Pune');
        await pumpEventQueue();
        expect(controller.processingStep, ProcessingStep.searching);
        expect(engine.searched, ['weather in Pune']);

        engine.searchGate!.complete(engine.sources);
        await pumpEventQueue();
        expect(controller.processingStep, ProcessingStep.summarizing);

        engine.summarizeGate!.complete('Sunny and 31 degrees.');
        await pumpEventQueue();
        expect(controller.status, VoiceAssistantStatus.responding);
        expect(controller.processingStep, isNull);
        expect(steps, [
          ProcessingStep.transcribing,
          ProcessingStep.searching,
          ProcessingStep.summarizing,
        ]);

        output.finish();
        await finishing;
        expect(controller.status, VoiceAssistantStatus.idle);
      },
    );

    test('answers when the input ends by itself', () async {
      await listen();
      input.say('who wrote Hamlet');
      input.finalWords = 'who wrote Hamlet';

      input.end();
      await pumpEventQueue();

      expect(engine.searched, ['who wrote Hamlet']);
      expect(controller.status, VoiceAssistantStatus.responding);
    });

    test(
      'falls back to the partial words when the final result is empty',
      () async {
        await listen();
        input.say('tallest mountain');
        input.finalWords = '   ';
        output.autoFinish = true;

        await controller.finishListening();

        expect(engine.searched, ['tallest mountain']);
      },
    );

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

    test('shows why the summary failed', () async {
      engine.summarizeError = const AnswerEngineException(
        'Groq is rate limiting requests.',
      );

      await askAndWaitForAnswer('news today');

      expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
      expect(controller.error!.message, 'Groq is rate limiting requests.');
      expect(output.spoken, isEmpty);
    });

    test('reports a failed summary', () async {
      engine.summarizeError = Exception('429');

      await askAndWaitForAnswer('news today');

      expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
      expect(output.spoken, isEmpty);
    });

    test('reports a missing summary key as not configured', () async {
      engine.summarizeError = const AnswerEngineNotConfiguredException(
        'Add a Groq API key.',
      );

      await askAndWaitForAnswer('news today');

      expect(controller.error!.kind, VoiceAssistantErrorKind.notConfigured);
    });

    test('treats an empty summary as a failure', () async {
      engine.summary = '  ';

      await askAndWaitForAnswer('news today');

      expect(controller.error!.kind, VoiceAssistantErrorKind.searchFailed);
    });

    group('history', () {
      late List<VoiceAnswer> saved;

      setUp(() {
        saved = [];
        controller.dispose();
        controller = VoiceAssistantController(
          speechInput: input,
          answerEngine: engine,
          speechOutput: output,
          saveAnswer: (answer) async => saved.add(answer),
        );
      });

      test('saves every answer before it is read out', () async {
        await askAndWaitForAnswer('capital of France');

        expect(controller.status, VoiceAssistantStatus.responding);
        expect(saved.single.query, 'capital of France');
        expect(saved.single.summary, '**Paris** is the capital of France.');
        expect(saved.single.sources, hasLength(1));
      });

      test('saves nothing when the search fails', () async {
        engine.searchError = const AnswerEngineException('offline');

        await askAndWaitForAnswer('news today');

        expect(saved, isEmpty);
      });

      test('still answers when the answer cannot be saved', () async {
        controller.dispose();
        controller = VoiceAssistantController(
          speechInput: input,
          answerEngine: engine,
          speechOutput: output,
          saveAnswer: (_) async => throw Exception('disk full'),
        );

        await askAndWaitForAnswer('capital of France');

        expect(controller.status, VoiceAssistantStatus.responding);
        expect(output.spoken, hasLength(1));
      });
    });

    test('still shows the answer when it cannot be spoken', () async {
      output.speakError = Exception('no TTS engine');

      await askAndWaitForAnswer('capital of France');

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.answer, isNotNull);
      expect(controller.error, isNull);
    });
  });

  group('speech errors', () {
    test('a timeout with nothing heard becomes a no-speech error', () async {
      await listen();

      input.fail(const SpeechInputException(SpeechInputErrorKind.noSpeech));
      await pumpEventQueue();

      expect(controller.error!.kind, VoiceAssistantErrorKind.noSpeech);
      expect(input.cancelCalls, 1);
    });

    test('a timeout after some words answers those words', () async {
      await listen();
      input.say('define serendipity');

      input.fail(const SpeechInputException(SpeechInputErrorKind.noSpeech));
      await pumpEventQueue();

      expect(engine.searched, ['define serendipity']);
      expect(controller.status, VoiceAssistantStatus.responding);
    });

    test('a recogniser failure becomes a speech error', () async {
      await listen();
      input.say('half a sentence');

      input.fail(const SpeechInputException(SpeechInputErrorKind.failed));
      await pumpEventQueue();

      expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
      expect(engine.searched, isEmpty);
    });
  });

  group('cancel and stop', () {
    test('cancel while listening closes the mic and drops the words', () async {
      await listen();
      input.say('never mind');

      await controller.cancel();

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.transcript, isEmpty);
      expect(input.cancelCalls, 1);

      // Late events from the recogniser are ignored.
      input.say('ghost words');
      input.level(0.9);
      input.end();
      await pumpEventQueue();
      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.transcript, isEmpty);
      expect(controller.level, 0);
      expect(engine.searched, isEmpty);
    });

    test('cancel while searching drops the late result', () async {
      engine.searchGate = Completer();
      await listen();
      input.finalWords = 'slow query';
      final finishing = controller.finishListening();
      await pumpEventQueue();
      expect(controller.processingStep, ProcessingStep.searching);

      await controller.cancel();
      engine.searchGate!.complete(engine.sources);
      await finishing;

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.answer, isNull);
      expect(engine.summarized, isEmpty);
      expect(output.spoken, isEmpty);
    });

    test('cancel while waiting for permission never opens the mic', () async {
      input.prepareGate = Completer();
      final starting = controller.startListening();

      await controller.cancel();
      input.prepareGate!.complete(SpeechReadiness.ready);
      await starting;

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(input.startCalls, 0);
    });

    test('stopSpeaking silences the answer but keeps the card', () async {
      await askAndWaitForAnswer('capital of France');
      expect(output.isSpeaking, isTrue);

      await controller.stopSpeaking();

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(output.stopCalls, 1);
      expect(controller.answer, isNotNull);
    });

    test(
      'cancel while speaking stops the voice and keeps the answer',
      () async {
        await askAndWaitForAnswer('capital of France');

        await controller.cancel();

        expect(controller.status, VoiceAssistantStatus.idle);
        expect(output.stopCalls, 1);
        expect(controller.answer, isNotNull);
        expect(controller.transcript, 'capital of France');
      },
    );

    test(
      'listening again while speaking stops speech and clears the answer',
      () async {
        await askAndWaitForAnswer('capital of France');

        await controller.startListening();

        expect(output.stopCalls, 1);
        expect(controller.status, VoiceAssistantStatus.listening);
        expect(controller.answer, isNull);
        expect(controller.transcript, isEmpty);
        expect(input.startCalls, 2);
      },
    );

    test('trying again after an error clears it', () async {
      input.readiness = SpeechReadiness.permissionDenied;
      await controller.startListening();
      expect(controller.status, VoiceAssistantStatus.error);

      input.readiness = SpeechReadiness.ready;
      await controller.startListening();

      expect(controller.status, VoiceAssistantStatus.listening);
      expect(controller.error, isNull);
    });
  });

  group('toggle (tapping the circle)', () {
    test('idle starts listening', () async {
      await controller.toggle();
      expect(controller.status, VoiceAssistantStatus.listening);
    });

    test('listening finishes the question', () async {
      await listen();
      input.finalWords = 'tap to send';
      output.autoFinish = true;

      await controller.toggle();

      expect(engine.searched, ['tap to send']);
    });

    test('processing cancels', () async {
      engine.searchGate = Completer();
      await listen();
      input.finalWords = 'slow';
      unawaited(controller.finishListening());
      await pumpEventQueue();

      await controller.toggle();

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(input.cancelCalls, 1);
    });

    test('responding stops speaking', () async {
      await askAndWaitForAnswer('capital of France');

      await controller.toggle();

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.answer, isNotNull);
    });

    test('error tries again', () async {
      input.readiness = SpeechReadiness.unavailable;
      await controller.toggle();
      input.readiness = SpeechReadiness.ready;

      await controller.toggle();

      expect(controller.status, VoiceAssistantStatus.listening);
    });
  });

  group('a plugin that fails to stop', () {
    // The overlay awaits these clean-ups before it closes, so they must not
    // throw or leave the controller half-way.
    test('cancel while listening still goes idle', () async {
      await listen();
      input.say('never mind');
      input.cancelError = StateError('recogniser gone');

      await controller.cancel();

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.transcript, isEmpty);
      expect(input.cancelCalls, 1);
      input.say('ghost words');
      await pumpEventQueue();
      expect(controller.transcript, isEmpty);
    });

    test(
      'cancel while speaking still goes idle and keeps the answer',
      () async {
        await askAndWaitForAnswer('capital of France');
        output.stopError = StateError('tts gone');

        await controller.cancel();

        expect(controller.status, VoiceAssistantStatus.idle);
        expect(controller.answer, isNotNull);
        expect(output.stopCalls, 1);
      },
    );

    test('stopSpeaking still goes idle', () async {
      await askAndWaitForAnswer('capital of France');
      output.stopError = StateError('tts gone');

      await controller.stopSpeaking();

      expect(controller.status, VoiceAssistantStatus.idle);
      expect(controller.answer, isNotNull);
    });

    test('listening again while speaking still opens the mic', () async {
      await askAndWaitForAnswer('capital of France');
      output.stopError = StateError('tts gone');

      await controller.startListening();

      expect(controller.status, VoiceAssistantStatus.listening);
      expect(input.startCalls, 2);

      // Not stuck "starting": a later run can begin again.
      await controller.cancel();
      await controller.startListening();
      expect(controller.status, VoiceAssistantStatus.listening);
      expect(input.startCalls, 3);
    });

    test(
      'an input that cannot start or be released still ends in an error',
      () async {
        input.startError = StateError('recogniser busy');
        input.cancelError = StateError('recogniser gone');

        await controller.startListening();

        expect(controller.status, VoiceAssistantStatus.error);
        expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
      },
    );

    test('a recogniser error still ends in an error', () async {
      await listen();
      input.cancelError = StateError('recogniser gone');

      input.fail(const SpeechInputException(SpeechInputErrorKind.failed));
      await pumpEventQueue();

      expect(controller.status, VoiceAssistantStatus.error);
      expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
    });

    test('dispose does not throw', () async {
      await listen();
      input.cancelError = StateError('recogniser gone');

      controller.dispose();
      await pumpEventQueue();

      expect(input.cancelCalls, 1);
    });
  });

  group('dispose', () {
    test('closes the mic and ignores late events', () async {
      await listen();

      controller.dispose();
      await pumpEventQueue();

      expect(input.cancelCalls, 1);
      // Would throw "used after being disposed" if it still notified.
      input.say('late');
      input.level(0.5);
      input.end();
      await pumpEventQueue();
    });

    test('stops speaking', () async {
      await askAndWaitForAnswer('capital of France');

      controller.dispose();
      await pumpEventQueue();

      expect(output.stopCalls, 1);
    });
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
