enum VoiceInputStatus { idle, starting, listening, stopping, processing }

enum VoiceInputProblem {
  permissionDenied,
  unavailable,
  nothingHeard,
  failed,
  transcriptionFailed,
}
