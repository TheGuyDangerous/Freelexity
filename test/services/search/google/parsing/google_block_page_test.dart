import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/google/google_fixture.dart';
import '../../../../helpers/google/google_parsing.dart';

import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  test('recognises each interstitial', () {
    expect(
      detectGoogleBlockPage(fixture('captcha.html')),
      SearchBlockReason.captcha,
    );
    expect(
      detectGoogleBlockPage(fixture('unusual_traffic.html')),
      SearchBlockReason.unusualTraffic,
    );
    expect(
      detectGoogleBlockPage(fixture('consent.html')),
      SearchBlockReason.consent,
    );
    expect(
      detectGoogleBlockPage(fixture('enable_javascript.html')),
      SearchBlockReason.unsupportedClient,
    );
    expect(
      detectGoogleBlockPage(fixture('unsupported_browser.html')),
      SearchBlockReason.unsupportedClient,
    );
    expect(
      detectGoogleBlockPage(fixture('forbidden.html')),
      SearchBlockReason.unsupportedClient,
    );
  });

  test('recognises the pages in the app language too', () {
    final unusual = fixture('unusual_traffic.html')
        .replaceAll("We're sorry...", 'Lo sentimos...')
        .replaceAll(
          'your computer or network may be sending automated queries',
          'es posible que tu ordenador o tu red estén enviando consultas '
              'automatizadas',
        );
    final unsupported = fixture('unsupported_browser.html')
        .replaceAll(
          'Your browser is not supported anymore.',
          'Tu navegador ya no es compatible.',
        )
        .replaceAll('Update your browser', 'Actualiza tu navegador');

    expect(unusual, isNot(contains('automated queries')));
    expect(unsupported, isNot(contains('not supported anymore')));
    expect(detectGoogleBlockPage(unusual), SearchBlockReason.unusualTraffic);
    expect(
      detectGoogleBlockPage(unsupported),
      SearchBlockReason.unsupportedClient,
    );
  });

  test('leaves real result pages alone', () {
    for (final page in [
      'web_results.html',
      'web_results_basic.html',
      'image_results.html',
      'image_results_basic.html',
      'image_results_script_only.html',
      'no_results.html',
    ]) {
      expect(detectGoogleBlockPage(fixture(page)), isNull, reason: page);
    }
  });

  test('a result that quotes the CAPTCHA page is not a block', () {
    final page = [
      '<div id="search"><div id="rso"><div class="g">',
      '<a href="https://example.com/why"><h3>Why Google says "unusual ',
      'traffic from your computer network"</h3></a>',
      '<div class="VwiC3b">Explains the g-recaptcha challenge.</div>',
      '</div></div></div>',
    ].join();
    expect(detectGoogleBlockPage(page), isNull);
    expect(parseGoogleWebResults(page).single.url, 'https://example.com/why');
  });
}
