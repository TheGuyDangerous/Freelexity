import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';

Map<String, Object> chatRequest({
  required String model,
  required String system,
  required String user,
  required int maxTokens,
  required double temperature,
  required bool isLive,
}) {
  if (model.trim().isEmpty) {
    throw SummarizationException(L10n.current.localServerChooseModel);
  }
  return {
    'model': model,
    'messages': [
      {'role': 'system', 'content': system},
      {'role': 'user', 'content': user},
    ],
    'max_tokens': maxTokens,
    'temperature': temperature,
    'stream': isLive,
  };
}
