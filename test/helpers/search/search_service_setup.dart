import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';

import '../llm/fake_writer.dart';
import 'fake_scraper.dart';
import 'fake_search_provider.dart';

class SearchServiceSetup {
  final FakeSearchProvider provider = FakeSearchProvider();
  final FakeScraper scraper = FakeScraper(
    otherPage: (url) => 'Content   of\n$url',
  );
  final List<String> errors = [];
  final FakeWriter writer = FakeWriter();

  late final Summarizer summarizer = Summarizer(
    createProvider: (_) async => writer,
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
