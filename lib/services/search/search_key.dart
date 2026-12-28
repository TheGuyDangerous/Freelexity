import '../../models/search_result.dart';
import '../../utils/search_language.dart';

String searchKey(SearchProviderType type, String query, int count) {
  final text = query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  return '${type.name}|${SearchLanguage.code()}|$count|$text';
}
