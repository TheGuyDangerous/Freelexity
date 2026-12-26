import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/settings/fake_apis.dart';
import '../../helpers/thread/thread_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('shows the images Brave finds, skipping those without a URL', (
    tester,
  ) async {
    await pumpThreadWithKeys(
      tester,
      fakeApis(
        braveImages: {
          'results': [
            {
              'thumbnail': {'src': 'https://img.example/jaguar.jpg'},
              'source': 'img.example',
              'favicon': 'https://img.example/favicon.ico',
            },
            {
              'thumbnail': {'src': ''},
              'source': 'empty.example',
            },
            {'thumbnail': <String, dynamic>{}, 'source': 'none.example'},
            {
              'thumbnail': {'src': 'https://cats.example/jaguar.png'},
            },
          ],
        },
      ),
    );

    expect(shownImages(tester), [
      {
        'url': 'https://img.example/jaguar.jpg',
        'websiteName': 'img.example',
        'favicon': 'https://img.example/favicon.ico',
      },
      {
        'url': 'https://cats.example/jaguar.png',
        'websiteName': null,
        'favicon': null,
      },
    ]);
  });

  testWidgets('shows no images when the Brave reply cannot be read', (
    tester,
  ) async {
    for (final reply in <Object?>[
      {'results': 'none'},
      {
        'results': [
          {'source': 'no-thumbnail.example'},
        ],
      },
      ['not', 'an', 'object'],
    ]) {
      final requested = <Uri>[];
      await pumpThreadWithKeys(
        tester,
        fakeApis(braveImages: reply, requested: requested),
      );

      expect(
        requested.map((url) => url.path),
        contains('/res/v1/images/search'),
      );
      expect(shownImages(tester), isEmpty, reason: '$reply');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
