import 'package:flutter/foundation.dart';

import '../../../models/search_result.dart';
import '../../../utils/rate_limiter.dart';
import '../search_exceptions.dart';
import '../search_provider.dart';
import 'google_browser.dart';
import 'google_checks.dart';
import 'google_links.dart';
import 'google_page.dart';

class GooglePageReader {
  static const Duration timeLimit = Duration(seconds: 12);
  static const Duration _pause = Duration(milliseconds: 50);
  static const int _looksAtAnEmptyPage = 30;

  final GoogleBrowser _browser;
  final GoogleChecks _checks;
  final Clock _clock;
  final Sleep _sleep;
  Future<void>? _closing;
  bool _isWarm = false;

  GooglePageReader(this._browser, this._checks, this._clock, this._sleep);

  Future<void> warmUp() async {
    if (_isWarm) return;
    _isWarm = true;
    await _quietly(() => _browser.open(googleStartPage));
  }

  Future<GooglePage> read(
    Uri address,
    String scriptName, {
    required int wanted,
    required IsCancelled isCancelled,
  }) async {
    await _closing;
    if (isCancelled()) throw const SearchCancelledException();
    _isWarm = true;
    try {
      await _browser.open(address);
    } on Object {
      throw const SearchNetworkException(SearchProviderType.google);
    }
    try {
      return await _waitForResults(address, scriptName, wanted, isCancelled);
    } finally {
      _closing = _quietly(_browser.leave);
    }
  }

  Future<void> _quietly(Future<void> Function() step) async {
    try {
      await step();
    } on Object catch (e) {
      debugPrint('Could not open or close a Google page: $e');
    }
  }

  Future<GooglePage> _waitForResults(
    Uri address,
    String scriptName,
    int wanted,
    IsCancelled isCancelled,
  ) async {
    Future<GooglePage?> look() async =>
        GooglePage.tryParse(await _browser.run(scriptName));

    var end = _clock().add(timeLimit);
    var emptyLooks = 0;
    GooglePage? shown;
    while (_clock().isBefore(end)) {
      if (isCancelled()) throw const SearchCancelledException();
      final page = await look();
      if (page != null && !page.isLeft && !page.isOutsideSearch) {
        shown = page;
        if (page.isCheck) {
          final opened = _clock();
          await _checks.solve(address, page, look);
          end = end.add(_clock().difference(opened));
          continue;
        }
        if (page.hasEnough(wanted)) return page;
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
