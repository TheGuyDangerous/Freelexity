import '../voice_assistant/speech_input.dart' show SpeechReadiness;

export '../voice_assistant/speech_input.dart' show SpeechReadiness;

/// What a [VoiceEngine] reports while its microphone is open.
class VoiceEngineEvents {
  const VoiceEngineEvents({
    required this.onWords,
    required this.onSpeech,
    required this.onStopped,
    required this.onError,
  });

  /// The words recognised so far. Engines without live results never call it.
  final void Function(String words) onWords;

  /// Someone is talking, even if no words are known yet.
  final void Function() onSpeech;

  /// The engine closed the microphone by itself.
  final void Function() onStopped;

  /// The engine failed and heard nothing it can use.
  final void Function(Object error) onError;
}

/// Turns speech into text: the phone's own recogniser or Whisper.
///
/// An engine only opens and closes the microphone. When to do that is up to
/// the VoiceInputController, so both engines behave the same.
abstract interface class VoiceEngine {
  /// Asks for the permissions if needed. Does not open the microphone.
  Future<SpeechReadiness> prepare();

  /// Opens the microphone. Completes when it is really on, throws when it
  /// could not be opened.
  Future<void> start(VoiceEngineEvents events);

  /// Closes the microphone and keeps what was heard for [result].
  Future<void> stop();

  /// The final words after [stop], or '' when nothing was understood.
  ///
  /// [silent] says that no speech was noticed, so an engine whose
  /// transcription is slow or costs money can skip it.
  Future<String> result({bool silent = false});

  /// Closes the microphone and throws away what was heard. Safe to call at
  /// any time, also while [start] is still busy.
  Future<void> cancel();

  /// Frees the engine for good. The microphone is closed by then.
  Future<void> dispose();
}
