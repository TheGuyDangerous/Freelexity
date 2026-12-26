import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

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
}
