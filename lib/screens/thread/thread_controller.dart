import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/thread_section.dart';
import '../../services/llm/related_questions_service.dart';
import '../../services/search/search_service.dart';

class ThreadController with ChangeNotifier {
  final SearchService _searchService;
  final RelatedQuestionsService _relatedQuestions;
  final List<ThreadSection> sections = [];
  bool _isLoading = false;
  bool _isClosed = false;

  ThreadController({
    SearchService? searchService,
    RelatedQuestionsService? relatedQuestions,
  }) : _searchService = searchService ?? SearchService(),
       _relatedQuestions = relatedQuestions ?? RelatedQuestionsService();

  bool get isLoading => _isLoading;

  void showSaved(List<dynamic> savedSections) {
    for (final section in savedSections) {
      sections.add(ThreadSection.fromJson(section as Map<String, dynamic>));
    }
  }

  void showAnswer(ThreadSection section) {
    sections.add(section);
    _loadRelatedQuestions(section);
    _loadImages(section);
  }

  Future<void> ask(BuildContext context, String question) async {
    if (_isLoading) return;
    final section = ThreadSection(query: question);
    sections.add(section);
    await search(context, section);
  }

  Future<void> search(BuildContext context, ThreadSection section) async {
    if (_isLoading) return;
    _update(() {
      section.failed = false;
      _isLoading = true;
    });
    Map<String, dynamic>? result;
    try {
      result = await _searchService.performSearch(context, section.query);
    } catch (e) {
      debugPrint('Error performing search: $e');
    }
    _update(() {
      section.searchResults =
          result?['searchResults'] as List<Map<String, dynamic>>?;
      section.summary = result?['summary'] as String?;
      section.failed = result == null;
      _isLoading = false;
    });
    if (result == null || _isClosed) return;

    await _loadRelatedQuestions(section);
    await _loadImages(section);
  }

  Future<void> _loadRelatedQuestions(ThreadSection section) async {
    final questions = await _relatedQuestions.generate(
      query: section.query,
      summary: section.summary ?? '',
    );
    if (questions.isEmpty) return;
    _update(() => section.relatedQuestions = questions);
  }

  Future<void> _loadImages(ThreadSection section) async {
    final prefs = await SharedPreferences.getInstance();
    final isEnabled = prefs.getBool('enableImageSearch') ?? true;
    final images = isEnabled
        ? await _searchService.searchImages(section.query)
        : <Map<String, String?>>[];
    _update(() => section.images = images);
  }

  void _update(VoidCallback change) {
    if (_isClosed) return;
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _isClosed = true;
    super.dispose();
  }
}
