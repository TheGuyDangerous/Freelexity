import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

const searchFailures = <SearchException>[
  SearchNetworkException(SearchProviderType.google),
  SearchLayoutException(SearchProviderType.google),
  SearchCheckNeededException(SearchProviderType.google),
  SearchCheckLeftException(SearchProviderType.google),
];
