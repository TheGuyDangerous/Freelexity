import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';

class FakeFlutterTts extends Fake implements FlutterTts {
  FakeFlutterTts({this.missing = const {}});

  final Set<String> missing;
  final List<String> calls = [];
  final List<String> spoken = [];
  dynamic speakResult = 1;
  Object? voiceError;
  VoidCallback? onComplete;
  VoidCallback? onCancel;
  ErrorHandler? onError;

  @override
  Future<dynamic> setLanguage(String language) async {
    calls.add('language $language');
    return missing.contains(language) ? 0 : 1;
  }

  @override
  Future<dynamic> setPitch(double pitch) async {
    calls.add('pitch $pitch');
  }

  @override
  Future<dynamic> setSpeechRate(double rate) async {
    calls.add('rate $rate');
  }

  @override
  Future<dynamic> setVoice(Map<String, String> voice) async {
    calls.add('voice ${voice['name']} ${voice['locale']}');
    if (voiceError case final error?) throw error;
  }

  @override
  Future<dynamic> setIosAudioCategory(
    IosTextToSpeechAudioCategory category,
    List<IosTextToSpeechAudioCategoryOptions> options, [
    IosTextToSpeechAudioMode mode = IosTextToSpeechAudioMode.defaultMode,
  ]) async {
    calls.add(
      '${category.name} ${options.map((option) => option.name).join(' ')}',
    );
  }

  @override
  Future<dynamic> awaitSpeakCompletion(bool awaitCompletion) async {
    calls.add('await $awaitCompletion');
  }

  @override
  void setCompletionHandler(VoidCallback callback) => onComplete = callback;

  @override
  void setCancelHandler(VoidCallback callback) => onCancel = callback;

  @override
  void setErrorHandler(ErrorHandler handler) => onError = handler;

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async {
    calls.add('speak $text');
    spoken.add(text);
    return speakResult;
  }

  @override
  Future<dynamic> stop() async {
    calls.add('stop');
    onCancel?.call();
    return 1;
  }
}
