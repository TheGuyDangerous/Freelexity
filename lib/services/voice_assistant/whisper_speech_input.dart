import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../whisper_service.dart';
import 'silence_detector.dart';
import 'speech_input.dart';

/// [SpeechInput] that records the question and sends it to Whisper (Groq)
/// for transcription, for users who turned on "Use Whisper" in settings.
///
/// Whisper has no live results, so the words only appear once [stop] has
/// transcribed the recording. The end of the question is found from the
/// input level with a [SilenceDetector]. When it only ever hears quiet, the
/// recording is reported as "no speech" and never sent: Whisper tends to
/// invent words (such as "Thank you.") for silent audio.
class WhisperSpeechInput implements SpeechInput {
  WhisperSpeechInput({
    AudioRecorder? recorder,
    Future<String> Function(List<int> audio)? transcribe,
    Future<Directory> Function()? temporaryDirectory,
    SilenceDetector Function()? silenceDetector,
    this.levelInterval = const Duration(milliseconds: 100),
  }) : _recorder = recorder ?? AudioRecorder(),
       _transcribe = transcribe ?? WhisperService().transcribeAudio,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory,
       _newDetector = silenceDetector ?? SilenceDetector.new;

  final AudioRecorder _recorder;
  final Future<String> Function(List<int> audio) _transcribe;
  final Future<Directory> Function() _temporaryDirectory;
  final SilenceDetector Function() _newDetector;
  final Duration levelInterval;

  StreamSubscription<Amplitude>? _levels;
  bool _recording = false;

  /// A [start] that is still opening the recorder.
  Future<void>? _pendingStart;

  @override
  Future<SpeechReadiness> prepare() async {
    // hasPermission() asks for the permission when it has not been granted.
    return await _recorder.hasPermission()
        ? SpeechReadiness.ready
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(SpeechInputCallbacks callbacks) {
    final starting = _start(callbacks);
    _pendingStart = starting;
    return starting.whenComplete(() {
      if (identical(_pendingStart, starting)) _pendingStart = null;
    });
  }

  Future<void> _start(SpeechInputCallbacks callbacks) async {
    final directory = await _temporaryDirectory();
    final path =
        '${directory.path}/assistant_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
    _recording = true;

    final detector = _newDetector();
    var ticks = 0;
    var ended = false;
    _levels = _recorder.onAmplitudeChanged(levelInterval).listen((amplitude) {
      if (!_recording) return;
      ticks++;
      final level = SilenceDetector.normalizeDbfs(amplitude.current);
      callbacks.onLevel(level);
      if (!ended && detector.add(level, levelInterval * ticks)) {
        ended = true;
        if (detector.heardSpeech) {
          callbacks.onEnd();
        } else {
          callbacks.onError(
            const SpeechInputException(
              SpeechInputErrorKind.noSpeech,
              'Only silence was recorded',
            ),
          );
        }
      }
    });
  }

  @override
  Future<String> stop() async {
    if (_pendingStart != null) {
      // Stopped before the recorder was even running: nothing said yet.
      await cancel();
      return '';
    }
    if (!_recording) return '';
    _recording = false;
    await _levels?.cancel();
    _levels = null;
    final path = await _recorder.stop();
    if (path == null) return '';

    final file = File(path);
    try {
      final audio = await file.readAsBytes();
      if (audio.isEmpty) return '';
      return (await _transcribe(audio)).trim();
    } catch (e) {
      throw SpeechInputException(SpeechInputErrorKind.failed, '$e');
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Future<void> cancel() async {
    final pendingStart = _pendingStart;
    if (pendingStart != null) {
      // Let the recorder finish starting, otherwise it would keep recording
      // after this cancel with nothing left to stop it.
      try {
        await pendingStart;
      } catch (_) {
        // start() reports its own failure.
      }
    }
    final wasRecording = _recording;
    _recording = false;
    await _levels?.cancel();
    _levels = null;
    // cancel() also deletes the partial recording.
    if (wasRecording) await _recorder.cancel();
  }
}
