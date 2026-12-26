import 'package:material_ui/material_ui.dart';

import '../../services/related_questions_service.dart';
import '../../services/search_service.dart';
import 'thread_screen_state.dart';

class ThreadScreen extends StatefulWidget {
  final String query;
  final List<Map<String, dynamic>> searchResults;
  final String summary;
  final List<dynamic>? savedSections;
  final Map<String, dynamic>? disambiguationInfo;

  /// Only tests pass one.
  final SearchService? searchService;

  /// Only tests pass one.
  final RelatedQuestionsService? relatedQuestionsService;

  const ThreadScreen({
    super.key,
    required this.query,
    required this.searchResults,
    required this.summary,
    this.savedSections,
    this.disambiguationInfo,
    this.searchService,
    this.relatedQuestionsService,
  });

  @override
  ThreadScreenState createState() => ThreadScreenState();
}
