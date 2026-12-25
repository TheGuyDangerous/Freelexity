import 'package:flutter_tts/flutter_tts.dart';

Future<void> initializeTts(FlutterTts flutterTts) async {
  await flutterTts.setLanguage("en-US");
  await flutterTts.setPitch(1.0);
  await flutterTts.setSpeechRate(0.5);
}
