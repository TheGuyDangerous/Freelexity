import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'silence_detector.dart';

class AssistantRecording {
  static const Duration _levelInterval = Duration(milliseconds: 100);

  final AudioRecorder _recorder;
  final Future<Directory> Function() _directory;

  StreamSubscription<Amplitude>? _levels;
  bool _recording = false;

  AssistantRecording({
    AudioRecorder? recorder,
    Future<Directory> Function()? directory,
  }) : _recorder = recorder ?? AudioRecorder(),
       _directory = directory ?? getTemporaryDirectory;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start(
    void Function(double level, Duration elapsed) onLevel,
  ) async {
    final directory = await _directory();
    final path =
        '${directory.path}/assistant_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
    _recording = true;

    var ticks = 0;
    _levels = _recorder.onAmplitudeChanged(_levelInterval).listen((amplitude) {
      if (!_recording) return;
      ticks++;
      final level = SilenceDetector.normalizeDbfs(amplitude.current);
      onLevel(level, _levelInterval * ticks);
    });
  }

  Future<File?> stop() async {
    if (!_recording) return null;
    await _stopLevels();
    final path = await _recorder.stop();
    return path == null ? null : File(path);
  }

  Future<void> cancel() async {
    final wasRecording = _recording;
    await _stopLevels();
    if (wasRecording) await _recorder.cancel();
  }

  Future<void> _stopLevels() async {
    _recording = false;
    await _levels?.cancel();
    _levels = null;
  }
}
