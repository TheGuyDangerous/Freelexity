import 'package:freelexity/services/search/google/google_search_service.dart';
import 'package:freelexity/services/search/google/web_view_google_browser.dart';

import 'stand_in_pages.dart';

class StandInGoogle extends WebViewGoogleBrowser {
  bool asksForCheck = true;
  int searches = 0;

  late final GoogleSearchService service = GoogleSearchService(browser: this);

  @override
  Future<void> open(Uri address) async {
    searches++;
    if (asksForCheck) return showCheck();
    await controller.loadHtmlString(resultsHtml, baseUrl: '$address');
  }

  Future<void> showCheck() => controller.loadHtmlString(
    checkHtml.replaceFirst('RESULTS', resultsHtml),
    baseUrl: 'https://www.google.com/sorry/index?continue=search',
  );

  Future<void> tickTheBox() => controller.runJavaScript('openGrid()');

  Future<void> solve() async {
    asksForCheck = false;
    await controller.runJavaScript('solve()');
  }
}
