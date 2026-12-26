import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../audio_session.dart';
import '../whisper_service.dart';
import 'speech_level_detector.dart';
import 'voice_engine.dart';

/// [VoiceEngine] that records the question and has Whisper transcribe it.
class WhisperVoiceEngine implements VoiceEngine {
  WhisperVoiceEngine({
    AudioRecorder? recorder,
    Future<String> Function(List<int> audio)? transcribe,
    Future<Directory> Function()? directory,
  }) : _recorder = recorder ?? AudioRecorder(),
       _transcribe = transcribe ?? WhisperService().transcribeAudio,
       _directory = directory ?? getTemporaryDirectory;

  final AudioRecorder _recorder;
  final Future<String> Function(List<int> audio) _transcribe;
  final Future<Directory> Function() _directory;

  static const Duration _levelInterval = Duration(milliseconds: 100);

  StreamSubscription<Amplitude>? _levels;
  bool _recording = false;
  File? _file;

  @override
  Future<SpeechReadiness> prepare() async {
    // Asks for the permission when the user has not decided yet.
    return await _recorder.hasPermission()
        ? SpeechReadiness.ready
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(VoiceEngineEvents events) async {
    final directory = await _directory();
    final file = _file = File(
      '${directory.path}/'
      'audio_${DateTime.now().microsecondsSinceEpoch}.m4a',
    );
    // Set first: if start() fails half way, cancel() still closes the recorder.
    _recording = true;
    await _recorder.start(const RecordConfig(), path: file.path);

    final detector = SpeechLevelDetector();
    _levels = _recorder.onAmplitudeChanged(_levelInterval).listen((level) {
      if (detector.isSpeech(level.current)) events.onSpeech();
    });
  }

  @override
  Future<void> stop() async {
    if (!_recording) return;
    await _levels?.cancel();
    _levels = null;
    await _recorder.stop();
    _recording = false;
    await releaseAudioSession();
  }

  @override
  Future<String> result({bool silent = false}) async {
    final file = _file;
    if (file == null) return '';
    try {
      if (silent || !await file.exists()) return '';
      return (await _transcribe(await file.readAsBytes())).trim();
    } finally {
      await _deleteRecording(file);
    }
  }

  @override
  Future<void> cancel() async {
    if (_recording) {
      await _levels?.cancel();
      _levels = null;
      await _recorder.cancel();
      _recording = false;
      await releaseAudioSession();
    }
    final file = _file;
    if (file != null) await _deleteRecording(file);
  }

  Future<void> _deleteRecording(File file) async {
    if (_file == file) _file = null;
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
