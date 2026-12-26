import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';

class FakeVoiceRecorder extends Fake implements AudioRecorder {
  bool allowed = true;
  bool recording = false;
  bool disposed = false;
  String? path;
  final levels = StreamController<Amplitude>.broadcast(sync: true);

  void level(double dbfs) => levels.add(Amplitude(current: dbfs, max: dbfs));

  @override
  Future<bool> hasPermission({bool request = true}) async => allowed;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    recording = true;
    this.path = path;
    File(path).writeAsBytesSync([1, 2, 3]);
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) => levels.stream;

  @override
  Future<String?> stop() async {
    recording = false;
    return path;
  }

  @override
  Future<void> cancel() async {
    recording = false;
    File(path!).deleteSync();
  }

  @override
  Future<void> dispose() async => disposed = true;
}
