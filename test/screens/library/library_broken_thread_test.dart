import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n.dart';
import '../../helpers/library_page.dart';
import '../../helpers/pump.dart';
import '../../helpers/route_recorder.dart';
import '../../helpers/saved_thread_file.dart';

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
      await saveThreadFile(tester, contents);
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
