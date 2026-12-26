import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/thread_section.dart';
import '../../services/llm/related_questions_service.dart';
import '../../services/search/direct/needs_no_search.dart';
import '../../services/search/search_exceptions.dart';
import '../../services/search/search_service.dart';
import '../../utils/safe_change_notifier.dart';

class ThreadController extends SafeChangeNotifier {
  final SearchService _searchService;
  final RelatedQuestionsService _relatedQuestions;
  final List<ThreadSection> sections = [];
  bool _isLoading = false;

  ThreadController({
    SearchService? searchService,
    RelatedQuestionsService? relatedQuestions,
  }) : _searchService = searchService ?? SearchService(),
       _relatedQuestions = relatedQuestions ?? RelatedQuestionsService();

  bool get isLoading => _isLoading;

  void showSaved(List<dynamic> savedSections) {
    final saved = savedSections.cast<Map<String, dynamic>>();
    sections.addAll(saved.map(ThreadSection.fromJson));
  }

  void showAnswer(ThreadSection section) {
    sections.add(section);
    _loadExtras(section);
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
      section.problem = null;
      _isLoading = true;
    });
    Map<String, dynamic>? result;
    try {
      result = await _searchService.performSearch(
        context,
        section.query,
        onDraft: (draft) => _update(() => section.showAnswer(draft)),
      );
    } on SearchCheckLeftException catch (e) {
      section.problem = e.userMessage;
    } catch (e) {
      debugPrint('Error performing search: $e');
    }
    _update(() {
      section.showAnswer(result);
      section.failed = result == null;
      _isLoading = false;
    });
    if (result != null && !isDisposed) await _loadExtras(section);
  }

  Future<void> _loadExtras(ThreadSection section) async {
    if (needsNoSearch(section.query)) return;
    await (_loadRelatedQuestions(section), _loadImages(section)).wait;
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
    if (!(prefs.getBool('enableImageSearch') ?? true)) return;
    final images = await _searchService.searchImages(
      section.query,
      isCancelled: () => isDisposed,
    );
    _update(() => section.images = images);
  }

  void _update(VoidCallback change) {
    if (isDisposed) return;
    change();
    notifyListeners();
  }
}
