import '../../l10n/l10n.dart';
import '../llm/summarization_provider.dart';
import 'search_exceptions.dart';

String searchErrorMessage(Object error) {
  if (error is SearchException) return error.userMessage;
  if (error is SummarizationException) return error.message;
  return L10n.current.searchConnectionError;
}
