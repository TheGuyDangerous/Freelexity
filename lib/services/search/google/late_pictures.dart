import 'package:flutter/foundation.dart';

import '../../../utils/rate_limiter.dart';
import '../search_provider.dart';
import 'google_browser.dart';
import 'google_page.dart';
import 'google_request.dart';

class LatePictures {
  static const Duration _pause = Duration(milliseconds: 200);
  static const int _mostLooks = 10;

  final GoogleBrowser _browser;
  final Sleep _sleep;
  Future<void> _watching = Future.value();
  IsCancelled _isOver = neverCancelled;

  LatePictures(this._browser, this._sleep);

  Future<void> stopWhen(IsCancelled isOver) async {
    _isOver = isOver;
    await _watching;
    _isOver = neverCancelled;
  }

  void leaveAfter(GooglePage? page, GoogleRequest request) {
    final onPage = request.onPage;
    final isDone = page == null || page.isComplete || onPage == null;
    _watching = isDone ? _leave() : _watch(request, onPage);
  }

  Future<void> _leave() async {
    try {
      await _browser.leave();
    } on Object catch (e) {
      debugPrint('Could not close the Google page: $e');
    }
  }

  Future<void> _watch(
    GoogleRequest request,
    ValueChanged<GooglePage> onPage,
  ) async {
    for (var look = 0; look < _mostLooks; look++) {
      await _sleep(_pause);
      if (_isOver() || request.isCancelled()) break;
      final reply = await _browser.run(request.scriptName);
      final page = GooglePage.tryParse(reply);
      if (page == null || page.isLeft || page.isCheck) break;
      if (page.results.isNotEmpty) onPage(page);
      if (page.isComplete) break;
    }
    await _leave();
  }
}
