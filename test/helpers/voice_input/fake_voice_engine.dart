import 'dart:async';

import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:freelexity/services/voice_input/voice_engine.dart';

class FakeVoiceEngine implements VoiceEngine {
  SpeechReadiness availability = SpeechReadiness.ready;

  String words = '';
  Object? startError;
  Object? stopError;

  Completer<void>? prepareGate;
  Completer<void>? startGate;
  Completer<void>? stopGate;
  Completer<void>? resultGate;

  bool micOn = false;
  final calls = <String>[];
  late VoiceEngineEvents events;

  @override
  Future<SpeechReadiness> prepare() async {
    calls.add('prepare');
    await prepareGate?.future;
    return availability;
  }

  @override
  Future<void> start(VoiceEngineEvents events) async {
    calls.add('start');
    this.events = events;
    await startGate?.future;
    micOn = true;
    if (startError != null) throw startError!;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    await stopGate?.future;
    if (stopError != null) throw stopError!;
    micOn = false;
  }

  @override
  Future<String> result() async {
    calls.add('result');
    await resultGate?.future;
    return words;
  }

  @override
  Future<void> cancel() async {
    calls.add('cancel');
    micOn = false;
  }
}
