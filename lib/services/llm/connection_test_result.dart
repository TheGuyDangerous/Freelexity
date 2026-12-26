class ConnectionTestResult {
  final bool success;
  final String message;
  final List<String> models;

  const ConnectionTestResult({
    required this.success,
    required this.message,
    this.models = const [],
  });
}
