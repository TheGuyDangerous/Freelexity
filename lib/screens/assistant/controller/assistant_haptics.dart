import 'package:flutter/services.dart';

import '../../../models/voice_assistant_models.dart';

Future<void> vibrateFor(VoiceAssistantStatus status) async {
  switch (status) {
    case VoiceAssistantStatus.listening:
      await HapticFeedback.lightImpact();
    case VoiceAssistantStatus.responding:
      await HapticFeedback.mediumImpact();
    case VoiceAssistantStatus.error:
      await HapticFeedback.heavyImpact();
    case VoiceAssistantStatus.idle:
    case VoiceAssistantStatus.processing:
      break;
  }
}
