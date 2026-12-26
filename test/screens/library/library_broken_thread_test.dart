import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app/pump.dart';
import '../../helpers/app/route_recorder.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/library/library_page.dart';
import '../../helpers/library/saved_thread_file.dart';

void main() {
  setUp(fillLibrary);

  for (final (name, contents) in [
    ('not JSON', 'not json'),
    ('not a JSON object', '["Saved jaguar"]'),
    ('missing its answer', '{"query": "Saved jaguar", "searchResults": []}'),
    (
      'of the wrong shape',
      '{"query": "Saved jaguar", "summary": "Big cats.", "searchResults": {}}',
    ),
  ]) {
    testWidgets('offers to search again when the saved thread file is $name', (
      tester,
    ) async {
      saveThreadFile(contents);
      final routes = RouteRecorder();
      await pumpLibrary(tester, routes: routes);

      await tester.tap(find.text('Saved jaguar'));
      await pumpUntil(
        tester,
        () => find.text('Search again').evaluate().isNotEmpty,
      );

      expect(routes.pushed, isEmpty);
      expect(
        find.text(stringsFor('en').librarySavedThreadFailed),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
