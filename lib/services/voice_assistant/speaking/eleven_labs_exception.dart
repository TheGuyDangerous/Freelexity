class ElevenLabsException implements Exception {
  final String message;

  const ElevenLabsException(this.message);

  @override
  String toString() => 'ElevenLabsException: $message';
}
