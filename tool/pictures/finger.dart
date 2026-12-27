import 'dart:async';
import 'dart:io';

class Finger {
  final String _device;
  final StreamController<String> _touches = StreamController<String>();
  late final StreamIterator<String> _waiting = StreamIterator(_touches.stream);
  final List<Completer<void>> _open = [];
  Process? _hand;
  bool _isTouching = false;

  Finger(this._device);

  Future<void> touch(String what) async {
    final done = Completer<void>();
    _open.add(done);
    _touches.add(what);
    _hand ??= await _start();
    await done.future.timeout(const Duration(minutes: 3));
  }

  Future<String> next() async {
    if (_isTouching) _open.removeAt(0).complete();
    _isTouching = await _waiting.moveNext();
    return _isTouching ? _waiting.current : 'stop';
  }

  Future<void> lift() async {
    unawaited(_touches.close());
    await _hand?.exitCode;
  }

  Future<Process> _start() => Process.start('xcodebuild', [
    'test-without-building',
    '-quiet',
    '-project',
    'tool/pictures/finger/Finger.xcodeproj',
    '-scheme',
    'Finger',
    '-destination',
    'id=$_device',
    '-derivedDataPath',
    'build/finger',
    '-parallel-testing-enabled',
    'NO',
  ], mode: ProcessStartMode.inheritStdio);
}
