import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../services/search/search_answer_builder.dart';
import '../../services/search/search_exceptions.dart';
import '../../services/search/search_service.dart';

class ThreadSearchController with ChangeNotifier {
  final SearchService _searchService;
  final Duration _slowAfter;

  SearchStage stage = SearchStage.searching;
  bool isSlow = false;
  bool isPaused = false;
  Timer? _slowTimer;
  bool _isClosed = false;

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
      );
    } on SearchCheckLeftException {
      _update(() => isPaused = true);
      return null;
    }
  }

  void _showStage(SearchStage newStage) {
    _slowTimer?.cancel();
    if (_isClosed) return;
    _slowTimer = Timer(_slowAfter, () => _update(() => isSlow = true));
    _update(() {
      stage = newStage;
      isSlow = false;
    });
  }

  void _update(VoidCallback change) {
    if (_isClosed) return;
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _isClosed = true;
    _slowTimer?.cancel();
    super.dispose();
  }
}
