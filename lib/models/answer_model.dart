import '../services/llm/llm_settings.dart';

class AnswerModel {
  final SummarizationProviderType provider;
  final String id;
  final String name;

  const AnswerModel({
    required this.provider,
    required this.id,
    required this.name,
  });

  bool isSame(AnswerModel? other) =>
      other != null && provider == other.provider && id == other.id;
}
