import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';

import '../../helpers/home_widget/quick_action_page.dart';
import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';

void main() {
  setUpQuickActionPage();

  testWidgets('searches for a photo Android kept while the app was stopped', (
    tester,
  ) async {
    final picker = FakePhotoPicker()..lost = testPhoto;
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        describer: fakeDescriber(query: 'Golden Gate Bridge'),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(queries, ['Golden Gate Bridge']);
    expect(picker.sources, isEmpty, reason: 'no camera is opened again');
    await dismissSnackBars(tester);
  });

  testWidgets('looks for a kept photo once', (tester) async {
    final picker = FakePhotoPicker();
    await pumpSearch(tester, imageSearch: fakeImageSearch(picker: picker));
    await tester.pump();
    await send(tester, QuickAction.voice);

    expect(picker.lostReads, 1);
    expect(queries, isEmpty);
  });
}
