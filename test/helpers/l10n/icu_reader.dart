import 'package:flutter_test/flutter_test.dart';

Set<String> placeholdersOf(String message) {
  final reader = IcuReader(message)..readMessage();
  expect(
    reader.position,
    message.length,
    reason: 'unbalanced braces in "$message"',
  );
  return reader.names;
}

class IcuReader {
  IcuReader(this.text);

  final String text;
  final names = <String>{};
  int position = 0;

  String get _char => text[position];
  bool get _atEnd => position >= text.length;

  void readMessage() {
    while (!_atEnd && _char != '}') {
      if (_char == '{') {
        position++;
        _readArgument();
      } else {
        position++;
      }
    }
  }

  void _readArgument() {
    final name = _readWord();
    expect(name, isNotEmpty, reason: 'empty argument in "$text"');
    names.add(name);
    _skipSpaces();
    if (_take('}')) return;
    expect(_take(','), isTrue, reason: 'bad argument "$name" in "$text"');
    _readWord();
    _skipSpaces();
    expect(_take(','), isTrue, reason: 'bad argument "$name" in "$text"');
    while (true) {
      _skipSpaces();
      if (_take('}')) return;
      expect(_atEnd, isFalse, reason: 'unclosed "$name" in "$text"');
      while (!_atEnd && _char != '{') {
        position++;
      }
      expect(_take('{'), isTrue, reason: 'case without text in "$text"');
      readMessage();
      expect(_take('}'), isTrue, reason: 'unclosed case in "$text"');
    }
  }

  String _readWord() {
    _skipSpaces();
    final start = position;
    while (!_atEnd && RegExp(r'\w').hasMatch(_char)) {
      position++;
    }
    return text.substring(start, position);
  }

  void _skipSpaces() {
    while (!_atEnd && _char.trim().isEmpty) {
      position++;
    }
  }

  bool _take(String char) {
    if (_atEnd || _char != char) return false;
    position++;
    return true;
  }
}
