import '../../../models/search_result.dart';
import '../../../widgets/web_check/web_check.dart';
import '../search_exceptions.dart';
import 'google_browser.dart';
import 'google_page.dart';

class GoogleChecks {
  final GoogleBrowser _browser;
  Future<void> Function(WebCheck check)? show;
  int _timesLeft = 0;

  GoogleChecks(this._browser);

  int get timesLeft => _timesLeft;

  Future<void> solve(
    Uri original,
    GooglePage page,
    Future<GooglePage?> Function() readPage,
  ) async {
    final show = this.show;
    if (show == null) {
      throw const SearchCheckNeededException(SearchProviderType.google);
    }
    await _browser.run('fit_to_screen');
    late final WebCheck check;
    check = WebCheck(
      address: page.address,
      original: original,
      goBack: _browser.goBack,
      askIfSolved: () => _isSolved(check, readPage),
    );
    await show(check);
    if (check.isSolved) return;
    _timesLeft++;
    throw const SearchCheckLeftException(SearchProviderType.google);
  }

  Future<bool> _isSolved(
    WebCheck check,
    Future<GooglePage?> Function() readPage,
  ) async {
    final page = await readPage();
    if (page == null) return false;
    final wasAside = check.isAside;
    check.showAddress(page.address, isAside: page.isOutsideSearch);
    if (page.isCheck && page.isNew) {
      await _browser.run('fit_to_screen');
      if (page.isRobotCheck && !wasAside) check.startNextRound();
    }
    return !page.isCheck && (page.results.isNotEmpty || page.isFinished);
  }
}
