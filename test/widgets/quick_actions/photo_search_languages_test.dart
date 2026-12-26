import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home_widget/quick_action_page.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/photo/fake_image_search.dart';
import '../../helpers/photo/fake_photo_picker.dart';

void main() {
  setUpQuickActionPage();

  for (final locale in translatedLocales) {
    testWidgets('names Claude in ${locale.languageCode}', (tester) async {
      await pumpSearch(
        tester,
        locale: locale,
        imageSearch: fakeImageSearch(describer: fakeDescriber(hasModel: false)),
      );

      await send(tester, QuickAction.camera);

      final strings = stringsFor(locale.languageCode);
      expect(find.text(strings.photoSearchNeedsModel), findsOneWidget);
      await dismissSnackBars(tester);
    });
  }

  testWidgets('looks at the photo in Hindi', (tester) async {
    final answer = Completer<void>();
    await pumpSearch(
      tester,
      locale: const Locale('hi'),
      imageSearch: fakeImageSearch(
        picker: FakePhotoPicker(image: testPhoto),
        describer: fakeDescriber(hold: answer.future),
      ),
    );

    await send(tester, QuickAction.gallery);

    expect(find.text('आपकी फ़ोटो देखी जा रही है...'), findsOneWidget);
    answer.complete();
    await tester.pumpAndSettle();
    expect(queries, ['Golden Gate Bridge history']);
  });
}
