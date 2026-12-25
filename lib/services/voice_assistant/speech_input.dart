/// Whether a [SpeechInput] can be used right now.
enum SpeechReadiness { ready, permissionDenied, unavailable }

enum SpeechInputErrorKind {
  /// Nothing was said before the recogniser gave up.
  noSpeech,

  /// Anything else (recogniser crash, network, transcription failure).
  failed,
}

class SpeechInputException implements Exception {
  const SpeechInputException(this.kind, [this.message = '']);

  final SpeechInputErrorKind kind;
  final String message;

  @override
  String toString() => 'SpeechInputException($kind, $message)';
}

/// What a running [SpeechInput] reports back while it listens.
class SpeechInputCallbacks {
  const SpeechInputCallbacks({
    required this.onWords,
    required this.onLevel,
    required this.onEnd,
    required this.onError,
  });

  /// The words recognised so far (partial results).
  final void Function(String words) onWords;

  /// Input loudness from 0 (silence) to 1 (loud), for the ripple.
  final void Function(double level) onLevel;

  /// The input decided the user has finished talking. The listener should
  /// call [SpeechInput.stop] to get the final words.
  final void Function() onEnd;

  final void Function(SpeechInputException error) onError;
}

/// A source of spoken words: the device recogniser or Whisper. Kept small so
/// the assistant can be tested without the microphone plugins.
abstract interface class SpeechInput {
  /// Asks for the microphone permission if needed and reports whether
  /// [start] can be called.
  Future<SpeechReadiness> prepare();

  Future<void> start(SpeechInputCallbacks callbacks);

  /// Ends the session and returns the final words ('' when nothing was
  /// understood).
  Future<String> stop();

  /// Ends the session and throws away whatever was heard.
  Future<void> cancel();
}
