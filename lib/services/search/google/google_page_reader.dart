import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../models/search_result.dart';
import '../../../utils/rate_limiter.dart';
import '../search_exceptions.dart';
import '../search_provider.dart';
import 'google_browser.dart';
import 'google_checks.dart';
import 'google_page.dart';
import 'late_pictures.dart';

class GooglePageReader {
  static const Duration timeLimit = Duration(seconds: 12);
  static const Duration _pause = Duration(milliseconds: 150);
  static const int _looksAtAnEmptyPage = 10;

  final GoogleBrowser _browser;
  final GoogleChecks _checks;
  final Clock _clock;
  final Sleep _sleep;

  late final LatePictures _latePictures = LatePictures(_browser, _sleep);

  GooglePageReader(this._browser, this._checks, this._clock, this._sleep);

  Future<GooglePage> read(
    Uri address,
    String scriptName, {
    required int wanted,
    required IsCancelled isCancelled,
    ValueChanged<GooglePage>? onPage,
  }) async {
    if (isCancelled()) throw const SearchCancelledException();
    await _latePictures.stop();
    try {
      await _browser.open(address);
    } on Object {
      throw const SearchNetworkException(SearchProviderType.google);
    }
    GooglePage? page;
    try {
      page = await _waitForResults(
        address,
        scriptName,
        wanted,
        isCancelled,
        onPage,
      );
      return page;
    } finally {
      if (page == null || page.isComplete || onPage == null) {
        unawaited(_browser.leave());
      } else {
        _latePictures.watch(scriptName, isCancelled, onPage);
      }
    }
  }

  Future<GooglePage> _waitForResults(
    Uri address,
    String scriptName,
    int wanted,
    IsCancelled isCancelled,
    ValueChanged<GooglePage>? onPage,
  ) async {
    Future<GooglePage?> look() async =>
        GooglePage.tryParse(await _browser.run(scriptName));

    var end = _clock().add(timeLimit);
    var emptyLooks = 0;
    var hasPage = false;
    while (_clock().isBefore(end)) {
      if (isCancelled()) throw const SearchCancelledException();
      final page = await look();
      if (page != null && !page.isLeft) {
        hasPage = true;
        if (page.isCheck) {
          final opened = _clock();
          await _checks.solve(address, page, look);
          end = end.add(_clock().difference(opened));
          continue;
        }
        if (page.hasEnough(wanted)) return page;
        if (page.results.isNotEmpty) onPage?.call(page);
        if (page.isFinished && ++emptyLooks == _looksAtAnEmptyPage) return page;
      }
      if (_browser.hasFailed) break;
      await _sleep(_pause);
    }
    throw hasPage && !_browser.hasFailed
        ? const SearchLayoutException(SearchProviderType.google)
        : const SearchNetworkException(SearchProviderType.google);
  }
}
