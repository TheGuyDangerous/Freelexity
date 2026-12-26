import '../voice_assistant/speech_input.dart' show SpeechReadiness;

export '../voice_assistant/speech_input.dart' show SpeechReadiness;

class VoiceEngineEvents {
  const VoiceEngineEvents({
    required this.onWords,
    required this.onSpeech,
    required this.onStopped,
    required this.onError,
  });

  final void Function(String words) onWords;

  final void Function() onSpeech;

  final void Function() onStopped;

  final void Function(Object error) onError;
}

abstract interface class VoiceEngine {
  Future<SpeechReadiness> prepare();

  Future<void> start(VoiceEngineEvents events);

  Future<void> stop();

  Future<String> result({bool silent = false});

  Future<void> cancel();

  Future<void> dispose();
}
