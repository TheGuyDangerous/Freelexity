import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/spread_sites.dart';

import '../../../helpers/search/fake_search_provider.dart';

void main() {
  List<String> spread(List<String> sites) => [
    for (final result in spreadSites([
      for (final (index, site) in sites.indexed)
        resultFrom(site, '$site $index', ''),
    ]))
      result.title,
  ];

  test('a third result of one site waits behind the others', () {
    expect(
      spread(['YouTube', 'YouTube', 'youtube.com', 'who.int', 'YouTube']),
      ['YouTube 0', 'YouTube 1', 'who.int 3', 'youtube.com 2', 'YouTube 4'],
    );
  });

  test('without others the order stays', () {
    expect(spread(['YouTube', 'YouTube', 'YouTube']), [
      'YouTube 0',
      'YouTube 1',
      'YouTube 2',
    ]);
  });
}
