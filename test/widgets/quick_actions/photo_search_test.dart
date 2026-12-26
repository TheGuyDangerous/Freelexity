import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:http/http.dart' as http;

import '../../helpers/l10n/l10n.dart';
import '../../helpers/home_widget/quick_action_page.dart';
import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';

import 'package:freelexity/services/photo/picked_image.dart';

final _en = stringsFor('en');

void main() {
  setUpQuickActionPage();

  testWidgets('turns a camera photo into a search', (tester) async {
    final picker = FakePhotoPicker(image: testPhoto);
    final groqAnswer = Completer<void>();
    final requests = <http.Request>[];
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        describer: fakeDescriber(
          query: '"Golden Gate Bridge history"',
          hold: groqAnswer.future,
          requests: requests,
        ),
      ),
    );

    await send(tester, QuickAction.camera);

    expect(picker.sources, [ImagePickSource.camera]);
    expect(find.text(_en.photoSearchReading), findsOneWidget);
    expect(queries, isEmpty);

    groqAnswer.complete();
    await tester.pump();
    await tester.pump();

    expect(queries, ['Golden Gate Bridge history']);
    final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
    final messages = (body['messages'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final content = (messages[0]['content'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(
      (content[1]['image_url'] as Map<String, dynamic>)['url'],
      startsWith('data:image/png;base64,'),
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.photoSearchReading), findsNothing);
  });

  testWidgets('searches with a photo from the gallery', (tester) async {
    final picker = FakePhotoPicker(image: testPhoto);
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        describer: fakeDescriber(query: 'red panda habitat'),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(picker.sources, [ImagePickSource.gallery]);
    expect(queries, ['red panda habitat']);
    await tester.pumpAndSettle();
  });
}
