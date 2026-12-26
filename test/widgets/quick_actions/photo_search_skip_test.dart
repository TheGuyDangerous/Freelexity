import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../helpers/home_widget/quick_action_page.dart';
import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';

import 'package:freelexity/services/photo/picked_image.dart';

void main() {
  setUpQuickActionPage();

  testWidgets('does nothing when the user cancels the picker', (tester) async {
    final requests = <http.Request>[];
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: FakePhotoPicker(),
        describer: fakeDescriber(requests: requests),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(queries, isEmpty);
    expect(requests, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('ignores a second photo search while one is running', (
    tester,
  ) async {
    final picker = FakePhotoPicker(image: testPhoto);
    final groqAnswer = Completer<void>();
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        describer: fakeDescriber(hold: groqAnswer.future),
      ),
    );

    await send(tester, QuickAction.camera);
    await send(tester, QuickAction.gallery);
    groqAnswer.complete();
    await tester.pump();
    await tester.pump();

    expect(picker.sources, [ImagePickSource.camera]);
    expect(queries, ['Golden Gate Bridge history']);
    await tester.pumpAndSettle();
  });
}
