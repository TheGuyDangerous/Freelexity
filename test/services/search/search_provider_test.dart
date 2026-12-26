import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  test('messages name the provider that failed', () {
    const google = SearchProviderType.google;
    expect(
      const SearchNetworkException(google).userMessage,
      startsWith('Could not reach Google'),
    );
    expect(
      const SearchLayoutException(google).userMessage,
      startsWith('Google has changed how its results look'),
    );
    expect(
      const SearchCheckLeftException(google).userMessage,
      startsWith('Your question is safe'),
    );
  });

  test('toString carries the type and provider for logs', () {
    expect(
      const SearchLayoutException(SearchProviderType.google).toString(),
      startsWith('SearchLayoutException(google)'),
    );
  });
}
