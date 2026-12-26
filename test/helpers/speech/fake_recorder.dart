import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';

class FakeRecorder extends Fake implements AudioRecorder {
  bool permission = true;
  List<int> audio = [1, 2, 3, 4];
  String? path;
  RecordConfig? config;
  Duration? amplitudeInterval;
  int cancelCalls = 0;
  final amplitudes = StreamController<Amplitude>.broadcast();

  Completer<void>? startGate;

  @override
  Future<bool> hasPermission({bool request = true}) async => permission;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    this.config = config;
    this.path = path;
    if (startGate != null) await startGate!.future;
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) {
    amplitudeInterval = interval;
    return amplitudes.stream;
  }

  @override
  Future<String?> stop() async {
    final target = path;
    if (target == null) return null;
    await File(target).writeAsBytes(audio);
    return target;
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
  }

  void level(double dbfs) =>
      amplitudes.add(Amplitude(current: dbfs, max: dbfs));
}
