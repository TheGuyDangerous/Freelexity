import 'dart:io';

import 'package:record/record.dart';

import '../../voice_input/whisper_service.dart';
import 'assistant_recording.dart';
import 'silence_detector.dart';
import 'speech_input.dart';

class WhisperSpeechInput implements SpeechInput {
  final AssistantRecording _recording;
  final Future<String> Function(List<int> audio) _transcribe;
  final SilenceDetector Function() _newDetector;

  Future<void>? _pendingStart;

  WhisperSpeechInput({
    AudioRecorder? recorder,
    Future<String> Function(List<int> audio)? transcribe,
    Future<Directory> Function()? temporaryDirectory,
    SilenceDetector Function()? silenceDetector,
  }) : _recording = AssistantRecording(
         recorder: recorder,
         directory: temporaryDirectory,
       ),
       _transcribe = transcribe ?? WhisperService().transcribeAudio,
       _newDetector = silenceDetector ?? SilenceDetector.new;

  @override
  Future<SpeechReadiness> prepare() async {
    return await _recording.hasPermission()
        ? SpeechReadiness.ready
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(SpeechInputCallbacks callbacks) {
    final starting = _record(callbacks);
    _pendingStart = starting;
    return starting.whenComplete(() {
      if (identical(_pendingStart, starting)) _pendingStart = null;
    });
  }

  Future<void> _record(SpeechInputCallbacks callbacks) {
    final detector = _newDetector();
    var ended = false;
    return _recording.start((level, elapsed) {
      callbacks.onLevel(level);
      if (ended || !detector.add(level, elapsed)) return;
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
    });
  }

  @override
  Future<String> stop() async {
    if (_pendingStart != null) {
      await cancel();
      return '';
    }
    final file = await _recording.stop();
    if (file == null) return '';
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
    try {
      await _pendingStart;
    } catch (_) {}
    await _recording.cancel();
  }
}
