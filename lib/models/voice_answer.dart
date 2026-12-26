import 'answer_source.dart';

class VoiceAnswer {
  final String query;
  final String summary;
  final String spokenText;
  final List<AnswerSource> sources;

  const VoiceAnswer({
    required this.query,
    required this.summary,
    required this.spokenText,
    required this.sources,
  });
}
