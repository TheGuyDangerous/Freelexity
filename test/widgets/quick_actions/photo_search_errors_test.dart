import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';

import '../../helpers/l10n.dart';
import '../../helpers/quick_action_page.dart';
import 'fakes.dart';

final _en = stringsFor('en');

void main() {
  setUpQuickActionPage();

  testWidgets('asks for a Groq key instead of opening the camera', (
    tester,
  ) async {
    final picker = FakeImagePicker(image: testPhoto);
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: picker,
        groq: fakeGroq(apiKey: null),
      ),
    );

    await send(tester, QuickAction.camera);

    expect(find.text(_en.photoSearchNeedsKeyOrServer), findsOneWidget);
    expect(picker.sources, isEmpty);
    expect(queries, isEmpty);
    await dismissSnackBars(tester);
  });

  testWidgets('says why the camera could not be opened', (tester) async {
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: FakeImagePicker(
          error: const ImagePickException('No camera for you.'),
        ),
      ),
    );

    await send(tester, QuickAction.camera);

    expect(find.text('No camera for you.'), findsOneWidget);
    expect(queries, isEmpty);
    await dismissSnackBars(tester);
  });

  testWidgets('says why Groq could not read the photo', (tester) async {
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(groq: fakeGroq(status: 401)),
    );

    await send(tester, QuickAction.gallery);
    await tester.pumpAndSettle();

    expect(
      find.text('Groq rejected your API key. Check it in Settings.'),
      findsOneWidget,
    );
    expect(find.text(_en.photoSearchReading), findsNothing);
    expect(queries, isEmpty);
    await dismissSnackBars(tester);
  });

  testWidgets('falls back to a general message for unexpected errors', (
    tester,
  ) async {
    await pumpSearch(
      tester,
      imageSearch: fakeImageSearch(
        picker: FakeImagePicker(error: StateError('broken')),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(find.text(_en.photoSearchFailed), findsOneWidget);
    await dismissSnackBars(tester);
  });
}
