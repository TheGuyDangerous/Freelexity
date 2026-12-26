import 'package:freelexity/services/llm/groq/groq_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';

import 'fake_scraper.dart';
import 'fake_search_provider.dart';
import 'search_service_fakes.dart';

class SearchServiceSetup {
  final FakeSearchProvider provider = FakeSearchProvider();
  final FakeScraper scraper = FakeScraper(
    otherPage: (url) => 'Content   of\n$url',
  );
  final List<String> errors = [];
  final FakeGroq groq = FakeGroq();

  late final Summarizer summarizer = Summarizer(
    createProvider: (_) async => GroqProvider(api: groq),
  );

  SearchService build() => SearchService(
    provider: provider,
    webScraperService: scraper,
    summarizer: summarizer,
    resultCache: TtlCache(ttl: const Duration(minutes: 10)),
    imageCache: TtlCache(ttl: const Duration(minutes: 10)),
    showError: errors.add,
  );
}
