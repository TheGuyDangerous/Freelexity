import '../../../models/voice_assistant_models.dart';

enum VoiceCircleMode {
  idle,
  listening,
  processing,
  responding;

  static VoiceCircleMode forStatus(VoiceAssistantStatus status) {
    switch (status) {
      case VoiceAssistantStatus.idle:
      case VoiceAssistantStatus.error:
        return VoiceCircleMode.idle;
      case VoiceAssistantStatus.listening:
        return VoiceCircleMode.listening;
      case VoiceAssistantStatus.processing:
        return VoiceCircleMode.processing;
      case VoiceAssistantStatus.responding:
        return VoiceCircleMode.responding;
    }
  }
}
