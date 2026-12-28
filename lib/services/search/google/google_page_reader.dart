import 'package:flutter/foundation.dart';

import '../../../models/search_result.dart';
import '../../../utils/rate_limiter.dart';
import '../search_exceptions.dart';
import 'google_browser.dart';
import 'google_checks.dart';
import 'google_links.dart';
import 'google_page.dart';
import 'google_request.dart';
import 'late_pictures.dart';

class GooglePageReader {
  static const Duration timeLimit = Duration(seconds: 12);
  static const Duration _pause = Duration(milliseconds: 50);
  static const int _looksAtAnEmptyPage = 30;

  final GoogleBrowser _browser;
  final GoogleChecks _checks;
  final Clock _clock;
  final Sleep _sleep;

  late final LatePictures _latePictures = LatePictures(_browser, _sleep);
  bool _isWarm = false;

  GooglePageReader(this._browser, this._checks, this._clock, this._sleep);

  Future<void> warmUp() async {
    if (_isWarm) return;
    _isWarm = true;
    try {
      await _browser.open(googleStartPage);
    } on Object catch (e) {
      debugPrint('Could not open Google early: $e');
    }
  }

  Future<GooglePage> read(GoogleRequest request) async {
    final isSearch = request.scriptName == 'results';
    await _latePictures.stopWhen(() => isSearch || request.isCancelled());
    if (request.isCancelled()) throw const SearchCancelledException();
    _isWarm = true;
    try {
      await _browser.open(request.address);
    } on Object {
      throw const SearchNetworkException(SearchProviderType.google);
    }
    GooglePage? page;
    try {
      return page = await _waitForResults(request);
    } finally {
      _latePictures.leaveAfter(page, request);
    }
  }

  Future<GooglePage> _waitForResults(GoogleRequest request) async {
    Future<GooglePage?> look() async =>
        GooglePage.tryParse(await _browser.run(request.scriptName));

    var end = _clock().add(timeLimit);
    var emptyLooks = 0;
    GooglePage? shown;
    while (_clock().isBefore(end)) {
      if (request.isCancelled()) throw const SearchCancelledException();
      final page = await look();
      if (page != null && !page.isLeft && !page.isOutsideSearch) {
        shown = page;
        if (page.isCheck) {
          final opened = _clock();
          await _checks.solve(request.address, page, look);
          end = end.add(_clock().difference(opened));
          continue;
        }
        if (request.isAnsweredBy(page)) return page;
        if (page.results.isNotEmpty) request.onPage?.call(page);
        if (page.isFinished && ++emptyLooks == _looksAtAnEmptyPage) return page;
      }
      if (_browser.hasFailed) break;
      await _sleep(_pause);
    }
    if (shown != null && shown.results.isNotEmpty) return shown;
    if (_browser.hasFailed || !(shown?.hasUnknownLayout ?? false)) {
      throw const SearchNetworkException(SearchProviderType.google);
    }
    throw const SearchLayoutException(SearchProviderType.google);
  }
}
