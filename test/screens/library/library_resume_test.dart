import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../../helpers/library/library_page.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('keeps an answer the assistant saved while the app was in the '
      'background', (tester) async {
    await pumpLibrary(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.runAsync(
      () => SharedPreferencesStorePlatform.instance.setValue(
        'StringList',
        'flutter.search_history',
        [
          entry('Asked the assistant', '2024-12-12T08:00:00.000'),
          entry('Older search', '2024-12-01T08:00:00.000'),
          entry('Newest search', '2024-12-11T08:00:00.000'),
        ],
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();

    expect(shownQueries(tester).first, 'Asked the assistant');

    final newestCard = find.ancestor(
      of: find.text('Newest search'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(
        of: newestCard,
        matching: find.widgetWithIcon(IconButton, Iconsax.trash),
      ),
    );
    await tester.pump();

    expect(await storedQueries('search_history'), [
      'Asked the assistant',
      'Older search',
    ]);
  });
}
