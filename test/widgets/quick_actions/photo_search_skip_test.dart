import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../helpers/quick_action_page.dart';
import 'fakes.dart';

void main() {
  setUpQuickActionPage();

  testWidgets('does nothing when the user cancels the picker', (tester) async {
    final requests = <http.Request>[];
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: FakeImagePicker(),
        groq: fakeGroq(requests: requests),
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
    final picker = FakeImagePicker(image: testPhoto);
    final groqAnswer = Completer<void>();
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        groq: fakeGroq(hold: groqAnswer.future),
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
