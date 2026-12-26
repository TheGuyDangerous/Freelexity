import '../../../services/voice_assistant/listening/speech_input.dart';

enum VoiceInputStatus { idle, starting, listening, stopping, processing }

enum VoiceInputProblem {
  permissionDenied,
  unavailable,
  nothingHeard,
  failed,
  transcriptionFailed,
}

VoiceInputProblem? problemFor(SpeechReadiness readiness) => switch (readiness) {
  SpeechReadiness.ready => null,
  SpeechReadiness.permissionDenied => VoiceInputProblem.permissionDenied,
  SpeechReadiness.unavailable => VoiceInputProblem.unavailable,
};
