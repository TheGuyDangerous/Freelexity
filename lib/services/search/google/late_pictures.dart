import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../utils/rate_limiter.dart';
import '../search_provider.dart';
import 'google_browser.dart';
import 'google_page.dart';

class LatePictures {
  static const Duration _pause = Duration(milliseconds: 200);
  static const int _mostLooks = 10;

  final GoogleBrowser _browser;
  final Sleep _sleep;
  Future<void> _watching = Future.value();
  bool _isStopped = false;

  LatePictures(this._browser, this._sleep);

  Future<void> stop() async {
    _isStopped = true;
    await _watching;
    _isStopped = false;
  }

  void watch(
    String scriptName,
    IsCancelled isCancelled,
    ValueChanged<GooglePage> onPage,
  ) => _watching = _watch(scriptName, isCancelled, onPage);

  Future<void> _watch(
    String scriptName,
    IsCancelled isCancelled,
    ValueChanged<GooglePage> onPage,
  ) async {
    for (var look = 0; look < _mostLooks; look++) {
      await _sleep(_pause);
      if (_isStopped || isCancelled()) break;
      final page = GooglePage.tryParse(await _browser.run(scriptName));
      if (page == null || page.isLeft || page.isCheck) break;
      if (page.results.isNotEmpty) onPage(page);
      if (page.isComplete) break;
    }
    await _browser.leave();
  }
}
