import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/google/google_search_service.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/fake_scraper.dart';
import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_fakes.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  testWidgets('a failure is not reported after the user left', (tester) async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});
    final reply = Completer<http.Response>();
    final service = SearchService(
      httpClient: MockClient((_) => reply.future),
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
      showError: setup.errors.add,
    );
    final context = await openSearchCaller(tester);

    final search = service.performSearch(context, 'flutter');
    await tester.pumpWidget(const SizedBox());
    reply.complete(http.Response('', 404));

    expect(await search, isNull);
    expect(setup.errors, isEmpty);
  });

  for (final provider in SearchProviderType.values) {
    testWidgets(
      'a ${provider.name} search the user left is not read or summarized',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'searchProvider': provider.name,
          'braveApiKey': 'brave-key',
        });
        final context = await openSearchCaller(tester);
        final scraper = FakeScraper();
        final resultCache = TtlCache<String, List<SearchResult>>(
          ttl: const Duration(minutes: 10),
        );

        final result = await tester.runAsync(() async {
          final asked = Completer<void>();
          final reply = Completer<http.Response>();
          final client = MockClient((_) {
            asked.complete();
            return reply.future;
          });
          final search = SearchService(
            httpClient: client,
            googleSearchService: GoogleSearchService(client: client),
            webScraperService: scraper,
            summarizer: setup.summarizer,
            resultCache: resultCache,
            showError: setup.errors.add,
          ).performSearch(context, 'flutter');

          await asked.future;
          await tester.pumpWidget(const SizedBox());
          expect(context.mounted, isFalse);
          reply.complete(
            http.Response(
              provider == SearchProviderType.google
                  ? setup.googlePage
                  : jsonEncode(braveWebBody),
              200,
              headers: {'content-type': 'text/html; charset=utf-8'},
            ),
          );
          return search;
        });

        expect(resultCache.length, 1, reason: 'the search itself succeeded');
        expect(result, isNull);
        expect(scraper.scraped, isEmpty);
        expect(setup.writer.query, isNull);
        expect(setup.errors, isEmpty);
      },
    );
  }
}
