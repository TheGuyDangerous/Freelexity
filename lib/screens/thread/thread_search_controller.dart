import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../models/thread_section.dart';
import '../../services/search/search_answer_builder.dart';
import '../../services/search/search_exceptions.dart';
import '../../services/search/search_service.dart';
import '../../utils/safe_change_notifier.dart';

class ThreadSearchController extends SafeChangeNotifier {
  final SearchService _searchService;
  final Duration _slowAfter;

  SearchStage stage = SearchStage.searching;
  bool isSlow = false;
  bool isPaused = false;
  ThreadSection? draft;
  Timer? _slowTimer;

  ThreadSearchController(this._slowAfter, {SearchService? searchService})
    : _searchService = searchService ?? SearchService();

  Future<Map<String, dynamic>?> search(
    BuildContext context,
    String query,
  ) async {
    _update(() => isPaused = false);
    try {
      return await _searchService.performSearch(
        context,
        query,
        onStage: _showStage,
        onDraft: (answer) => _update(
          () => draft = ThreadSection(query: query)..showAnswer(answer),
        ),
      );
    } on SearchCheckLeftException {
      _update(() => isPaused = true);
      return null;
    }
  }

  void _showStage(SearchStage newStage) {
    _slowTimer?.cancel();
    if (isDisposed) return;
    _slowTimer = Timer(_slowAfter, () => _update(() => isSlow = true));
    _update(() {
      stage = newStage;
      isSlow = false;
    });
  }

  void _update(VoidCallback change) {
    if (isDisposed) return;
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }
}
