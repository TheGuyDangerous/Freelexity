import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/search/brave_replies.dart';
import '../../../helpers/search/json_replies.dart';

void main() {
  late FakeBrave server;

  setUp(() => server = FakeBrave());

  test(
    'maps thumbnails, sources and favicons like the thread screen did',
    () async {
      final provider = server.provider((_) async => jsonReply(imagesBody));

      final images = await provider.searchImages('flutter logo');

      expect(server.requests.single.url.path, '/res/v1/images/search');
      expect(images.map((i) => i.toMap()), [
        {
          'url': 'https://imgs.search.brave.com/flutter.png',
          'websiteName': 'docs.flutter.dev',
          'favicon': 'https://imgs.search.brave.com/favicon.png',
        },
        {
          'url': 'https://imgs.search.brave.com/dart.png',
          'websiteName': null,
          'favicon': 'https://dart.dev/favicon.ico',
        },
      ]);
    },
  );
}
