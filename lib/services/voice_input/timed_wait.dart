import 'dart:async';

class TimedWait {
  final _completer = Completer<void>();
  late final Timer _timer;

  TimedWait(Duration timeout) {
    _timer = Timer(timeout, end);
  }

  Future<void> get done => _completer.future;

  void end() {
    _timer.cancel();
    if (!_completer.isCompleted) _completer.complete();
  }
}
