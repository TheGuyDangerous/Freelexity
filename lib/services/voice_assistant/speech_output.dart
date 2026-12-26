abstract interface class SpeechOutput {
  Future<void> speak(String text);

  Future<void> stop();
}
