import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/timely_question.dart';

void main() {
  for (final question in [
    'India news',
    'bihar election results',
    'weather in Pune today?',
    '¿Qué tiempo hace hoy?',
    "météo aujourd'hui",
    'आज का मौसम',
    'aaj ka mausam',
  ]) {
    test('"$question" stays fresh', () => expect(isTimely(question), isTrue));
  }

  for (final question in [
    'how do vaccines work',
    'difference between ghee and butter',
    'भारत का संविधान किसने लिखा',
  ]) {
    test('"$question" may be kept', () => expect(isTimely(question), isFalse));
  }
}
