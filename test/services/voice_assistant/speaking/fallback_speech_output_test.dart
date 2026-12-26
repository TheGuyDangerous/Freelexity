import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/speaking/eleven_labs_exception.dart';
import 'package:freelexity/services/voice_assistant/speaking/fallback_speech_output.dart';
import 'package:freelexity/services/voice_assistant/speaking/speech_output.dart';

class _FakeOutput implements SpeechOutput {
  _FakeOutput({this.error});

  final Object? error;
  final List<String> spoken = [];
  int stops = 0;

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
    if (error case final error?) throw error;
  }

  @override
  Future<void> stop() async => stops++;
}

void main() {
  test('uses the phone voice when ElevenLabs fails', () async {
    final primary = _FakeOutput(
      error: const ElevenLabsException('no connection'),
    );
    final fallback = _FakeOutput();

    await FallbackSpeechOutput(
      primary: primary,
      fallback: fallback,
    ).speak('Paris.');

    expect(primary.spoken, ['Paris.']);
    expect(fallback.spoken, ['Paris.']);
  });

  test('keeps to ElevenLabs when it works', () async {
    final primary = _FakeOutput();
    final fallback = _FakeOutput();

    await FallbackSpeechOutput(
      primary: primary,
      fallback: fallback,
    ).speak('Paris.');

    expect(fallback.spoken, isEmpty);
  });

  test('stop silences both', () async {
    final primary = _FakeOutput();
    final fallback = _FakeOutput();

    await FallbackSpeechOutput(primary: primary, fallback: fallback).stop();

    expect([primary.stops, fallback.stops], [1, 1]);
  });
}
