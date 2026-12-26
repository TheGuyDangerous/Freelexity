import '../models/disambiguation_option_model.dart';
import 'query_keywords.dart';

class QueryEnhancementService {
  String enhanceQuery(
    String originalQuery,
    DisambiguationOption selectedOption,
  ) {
    final enhanced = selectedOption.enhancedQuery;
    if (enhanced.isNotEmpty && enhanced != originalQuery) return enhanced;

    final keywords = queryKeywords(selectedOption.context);
    if (keywords.isEmpty) return '$originalQuery ${selectedOption.displayText}';
    return '$originalQuery ${keywords.take(3).join(' ')}';
  }
}
