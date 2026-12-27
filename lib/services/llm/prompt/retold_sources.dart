import 'question_language.dart';
import 'question_topic.dart';
import 'retold_source.dart';
import 'source_line.dart';
import 'telling_words.dart';

const int _mostSources = 9;
const int _shortestText = 40;
const int _tokens = 2000;

List<RetoldSource> retoldSources(String question, String content) {
  final language = languageOf(question);
  final topic = QuestionTopic(question);
  final found = <(String, String)>[];
  final told = <String>{};
  for (final line in sourceLine.allMatches(content)) {
    if (found.length == _mostSources) break;
    final text = line[4]!;
    final isUseful = switch (language) {
      'Hindi' => isHindi(text),
      hinglish => true,
      _ => topic.isIn(line[0]!),
    };
    final words = tellingWords(text);
    final news = words.difference(told).length;
    final isNew = news * 2 >= words.length;
    if (!isUseful || !isNew || text.length < _shortestText) continue;
    told.addAll(words);
    found.add((line[1]!, text));
  }
  return [
    for (final (number, text) in found)
      RetoldSource.fitted(number, text, _tokens ~/ found.length),
  ];
}
