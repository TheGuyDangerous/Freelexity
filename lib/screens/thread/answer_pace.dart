import 'dart:async';

import '../../utils/whole_words.dart';

class AnswerPace {
  static const Duration pause = Duration(milliseconds: 120);

  final void Function(String text) onText;
  String? _waiting;
  Timer? _timer;

  AnswerPace(this.onText);

  void add(String text) {
    _waiting = text;
    if (_timer == null) _showWaiting();
  }

  void _showWaiting() {
    final text = _waiting;
    _waiting = null;
    _timer = null;
    if (text == null) return;
    onText(wholeWords(text));
    _timer = Timer(pause, _showWaiting);
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _waiting = null;
  }
}
