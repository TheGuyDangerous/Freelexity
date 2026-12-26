enum SpeechReadiness { ready, permissionDenied, unavailable }

enum SpeechInputErrorKind { noSpeech, failed }

class SpeechInputException implements Exception {
  const SpeechInputException(this.kind, [this.message = '']);

  final SpeechInputErrorKind kind;
  final String message;

  @override
  String toString() => 'SpeechInputException($kind, $message)';
}

class SpeechInputCallbacks {
  const SpeechInputCallbacks({
    required this.onWords,
    required this.onLevel,
    required this.onEnd,
    required this.onError,
  });

  final void Function(String words) onWords;

  final void Function(double level) onLevel;

  final void Function() onEnd;

  final void Function(SpeechInputException error) onError;
}

abstract interface class SpeechInput {
  Future<SpeechReadiness> prepare();

  Future<void> start(SpeechInputCallbacks callbacks);

  Future<String> stop();

  Future<void> cancel();
}
