import 'package:material_ui/material_ui.dart';

import '../../services/llm/related_questions_service.dart';
import '../../services/search/search_service.dart';
import 'thread_screen_state.dart';

class ThreadScreen extends StatefulWidget {
  final String query;
  final List<Map<String, dynamic>>? searchResults;
  final String? summary;
  final List<dynamic>? savedSections;
  final SearchService? searchService;
  final RelatedQuestionsService? relatedQuestionsService;
  final Duration slowAfter;

  const ThreadScreen({
    super.key,
    required this.query,
    this.searchResults,
    this.summary,
    this.savedSections,
    this.searchService,
    this.relatedQuestionsService,
    this.slowAfter = const Duration(seconds: 12),
  });

  @override
  ThreadScreenState createState() => ThreadScreenState();
}
