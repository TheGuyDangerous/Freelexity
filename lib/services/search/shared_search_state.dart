import 'package:http/http.dart' as http;

import '../../models/search_result.dart';
import '../../utils/ttl_cache.dart';
import 'google/google_search_service.dart';

final http.Client sharedHttpClient = http.Client();

final GoogleSearchService sharedGoogleSearch = GoogleSearchService(
  client: sharedHttpClient,
);

final TtlCache<String, List<SearchResult>> sharedResultCache = TtlCache(
  ttl: const Duration(minutes: 10),
  maxEntries: 30,
);

final TtlCache<String, List<ImageResult>> sharedImageCache = TtlCache(
  ttl: const Duration(minutes: 10),
  maxEntries: 30,
);
