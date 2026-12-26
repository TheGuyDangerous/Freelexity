import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../models/thread_part.dart';
import '../../models/thread_section.dart';
import '../../services/llm/related_questions_service.dart';
import '../../services/search/direct/needs_no_search.dart';
import '../../services/search/search_service.dart';
import '../../utils/safe_change_notifier.dart';
import 'live_section.dart';
import 'section_extras.dart';

class ThreadController extends SafeChangeNotifier {
  final Duration slowAfter;
  final VoidCallback? onFirstAnswer;
  final SearchService _searchService;
  final List<ThreadSection> sections = [];
  late final SectionExtras extras;
  LiveSection? _live;

  ThreadController({
    SearchService? searchService,
    RelatedQuestionsService? relatedQuestions,
    this.slowAfter = const Duration(seconds: 12),
    this.onFirstAnswer,
  }) : _searchService = searchService ?? SearchService() {
    extras = SectionExtras(
      searchService: _searchService,
      relatedQuestions: relatedQuestions ?? RelatedQuestionsService(),
      isCancelled: () => isDisposed,
      update: _update,
    );
  }

  bool get isLoading => _live != null;

  bool get canSave => sections.isNotEmpty && sections.first.isAnswered;

  bool get hasSkeletons =>
      sections.any((section) => section.loading.isNotEmpty);

  void showSaved(List<dynamic> savedSections) {
    final saved = savedSections.cast<Map<String, dynamic>>();
    sections.addAll(saved.map(ThreadSection.fromJson));
  }

  void showAnswer(
    String query,
    String summary,
    List<Map<String, dynamic>>? searchResults,
  ) {
    final section = ThreadSection(
      query: query,
      summary: summary,
      searchResults: searchResults,
    );
    sections.add(section);
    if (needsNoSearch(query)) return;
    extras.loadRelated(section);
    extras.loadImages(section);
  }

  Future<void> ask(BuildContext context, String question) async {
    if (isLoading) return;
    final section = ThreadSection(query: question);
    sections.add(section);
    await search(context, section);
  }

  Future<void> search(BuildContext context, ThreadSection section) async {
    if (isLoading) return;
    final live = _live = LiveSection(
      section: section,
      searchService: _searchService,
      extras: extras,
      slowAfter: slowAfter,
      update: _update,
    );
    final isAnswered = await live.search(context);
    _update(() => _live = null);
    if (!isAnswered || isDisposed) return;
    if (section == sections.first) onFirstAnswer?.call();
    if (section.loading.contains(ThreadPart.related)) {
      await extras.loadRelated(section);
    }
  }

  void _update(VoidCallback change) {
    if (isDisposed) return;
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _live?.stop();
    super.dispose();
  }
}
