import 'dart:async';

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
    onText(_wholeWords(text));
    _timer = Timer(pause, _showWaiting);
  }

  String _wholeWords(String text) {
    final end = text.lastIndexOf(RegExp(r'\s'));
    return end > 0 ? text.substring(0, end) : text;
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _waiting = null;
  }
}
