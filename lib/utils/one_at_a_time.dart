class OneAtATime {
  Future<void>? _last;

  Future<T> run<T>(Future<T> Function() job) {
    final result = _last?.then((_) => job()) ?? job();
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }
}
