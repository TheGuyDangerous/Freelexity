import 'dart:io';

class Simulator {
  static const String _app = 'com.sannidhya.freelexity';

  final String id;

  const Simulator(this.id);

  Future<void> startApp() =>
      _simctl(['launch', '--terminate-running-process', id, _app]);

  Future<void> takePicture(String file) =>
      _simctl(['io', id, 'screenshot', file]);

  Future<void> setTextSize(String size) =>
      _simctl(['ui', id, 'content_size', size]);

  Future<void> _simctl(List<String> arguments) async {
    final result = await Process.run('xcrun', ['simctl', ...arguments]);
    if (result.exitCode != 0) throw StateError('${result.stderr}');
  }
}
