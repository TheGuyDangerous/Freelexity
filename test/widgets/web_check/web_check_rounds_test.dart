import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/web_check/web_check_page.dart';

void main() {
  testWidgets('says kindly that there is one more', (tester) async {
    final sheet = WebCheckTester(tester);
    await sheet.open();

    sheet.check.startNextRound();
    await tester.pump();

    expect(find.textContaining('One more, sorry'), findsOneWidget);
    expect(sheet.isClosed, isFalse);
    await sheet.close();
  });

  for (final (button, opened) in [
    ('Open in browser', ['https://www.google.com/search?q=jaguar']),
    ('Try again later', <String>[]),
  ]) {
    testWidgets('after three in a row it offers "$button"', (tester) async {
      final sheet = WebCheckTester(tester);
      await sheet.open();
      for (var i = 0; i < 3; i++) {
        sheet.check.startNextRound();
      }
      await tester.pumpAndSettle();

      expect(find.byType(Placeholder), findsNothing);
      sheet.isSolved = true;
      await sheet.wait();
      expect(sheet.check.isSolved, isFalse);

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(sheet.isClosed, isTrue);
      expect(sheet.openedInBrowser.map((url) => '$url'), opened);
    });
  }
}
