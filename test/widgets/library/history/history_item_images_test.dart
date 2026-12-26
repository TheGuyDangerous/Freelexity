import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/library/history_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows up to three valid image thumbnails', (tester) async {
    await pumpHistory(tester, [
      {
        ...savedItem,
        'images': [
          {'url': 'https://img.example/1.jpg'},
          {'url': null},
          'not a map',
          {'url': 'https://img.example/2.jpg'},
          {'url': 'https://img.example/3.jpg'},
          {'url': 'https://img.example/4.jpg'},
        ],
      },
    ]);

    final urls = tester
        .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
        .map((image) => image.imageUrl);
    expect(urls, [
      'https://img.example/1.jpg',
      'https://img.example/2.jpg',
      'https://img.example/3.jpg',
    ]);
  });

  testWidgets('shows no thumbnails for an item without images', (tester) async {
    await pumpHistory(tester, [historyItem]);

    expect(find.byType(CachedNetworkImage), findsNothing);
  });
}
