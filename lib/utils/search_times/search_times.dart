import 'package:flutter/foundation.dart';

import 'search_step.dart';

final SearchTimes searchTimes = SearchTimes();

class SearchTimes extends ChangeNotifier {
  static const bool isBuiltIn = bool.fromEnvironment('SEARCH_TIMES');
  static const int shownQuestions = 3;

  final bool _isOn;
  final Stopwatch _watch = Stopwatch();
  final List<Map<SearchStep, int>> questions = [];

  SearchTimes({this._isOn = isBuiltIn});

  void start() {
    if (!_isOn) return;
    _watch
      ..reset()
      ..start();
    questions.insert(0, {});
    if (questions.length > shownQuestions) questions.removeLast();
    notifyListeners();
  }

  void mark(SearchStep step) {
    if (!_isOn || questions.isEmpty) return;
    if (questions.first.containsKey(step)) return;
    questions.first[step] = _watch.elapsedMilliseconds;
    notifyListeners();
  }
}
