import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/google/fake_google.dart';
import '../../../helpers/google/google_fixture.dart';

import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  late FakeGoogle fake;

  setUp(() => fake = FakeGoogle());

  test(
    'a CAPTCHA fails at once, then pauses Google for the cooldown',
    () async {
      var body = html(fixture('captcha.html'), 429);
      final google = fake.service((_) async => body);

      await expectLater(
        google.search('flutter'),
        throwsA(
          isA<SearchBlockedException>()
              .having((e) => e.reason, 'reason', SearchBlockReason.captcha)
              .having((e) => e.provider, 'provider', SearchProviderType.google),
        ),
      );
      expect(fake.requests, hasLength(1), reason: 'no retries on a CAPTCHA');

      await expectLater(
        google.searchImages('flutter'),
        throwsA(isA<SearchBlockedException>()),
      );
      expect(fake.requests, hasLength(1), reason: 'cooldown skips the network');

      fake.now = fake.now.add(const Duration(minutes: 5));
      body = html(fixture('web_results.html'));
      expect(await google.search('flutter', maxResults: 1), hasLength(1));
      expect(fake.requests, hasLength(2));
    },
  );

  test('unusual traffic pages are reported as such', () async {
    final google = fake.service(
      (_) async => html(fixture('unusual_traffic.html'), 403),
    );

    await expectLater(
      google.search('flutter'),
      blockedBy(SearchBlockReason.unusualTraffic),
    );
  });

  test(
    'consent and enable-JavaScript pages pause Google for a minute',
    () async {
      var body = html(fixture('consent.html'));
      final google = fake.service((_) async => body);

      await expectLater(
        google.search('flutter'),
        blockedBy(SearchBlockReason.consent),
      );
      await expectLater(
        google.search('flutter'),
        blockedBy(SearchBlockReason.consent),
      );
      expect(
        fake.requests,
        hasLength(1),
        reason: 'the retry did not call Google',
      );

      fake.now = fake.now.add(const Duration(minutes: 1));
      body = html(fixture('enable_javascript.html'));
      await expectLater(
        google.search('flutter'),
        blockedBy(SearchBlockReason.unsupportedClient),
      );
      expect(fake.requests, hasLength(2));
    },
  );
}
