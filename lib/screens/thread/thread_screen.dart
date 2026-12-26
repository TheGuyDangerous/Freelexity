import 'package:material_ui/material_ui.dart';

import '../../services/llm/related_questions_service.dart';
import '../../services/search/search_service.dart';
import 'thread_screen_state.dart';

class ThreadScreen extends StatefulWidget {
  final String query;
  final List<Map<String, dynamic>> searchResults;
  final String summary;
  final String? model;
  final List<dynamic>? savedSections;
  final SearchService? searchService;
  final RelatedQuestionsService? relatedQuestionsService;

  const ThreadScreen({
    super.key,
    required this.query,
    required this.searchResults,
    required this.summary,
    this.model,
    this.savedSections,
    this.searchService,
    this.relatedQuestionsService,
  });

  @override
  ThreadScreenState createState() => ThreadScreenState();
}
