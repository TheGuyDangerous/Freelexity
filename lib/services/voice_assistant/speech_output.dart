/// Reads text out loud.
abstract interface class SpeechOutput {
  /// Completes once the text has been spoken, or once [stop] is called.
  Future<void> speak(String text);

  Future<void> stop();
}
