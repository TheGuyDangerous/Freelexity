import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/search/search_start_page.dart';

void main() {
  testWidgets('scrolls the first row left and the second row right', (
    tester,
  ) async {
    await pumpSearchStart(tester);
    final [first, second] = suggestionRows(tester);
    expect(first.offset, 0);

    await tester.pump(const Duration(milliseconds: 16));
    expect(first.offset, closeTo(1, 0.01));
    final secondStart = second.offset;
    expect(secondStart, greaterThan(1000));

    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 8));
    }
    expect(first.offset, closeTo(11, 0.01));
    expect(second.offset, closeTo(secondStart - 10, 0.01));
  });

  testWidgets('wraps a row around when it reaches the end', (tester) async {
    await pumpSearchStart(tester);
    final [first, second] = suggestionRows(tester);

    first.jumpTo(first.position.maxScrollExtent);
    await tester.pump();
    first.jumpTo(first.position.maxScrollExtent - 0.5);
    second.jumpTo(0.5);
    final secondEnd = second.position.maxScrollExtent;
    await tester.pump(const Duration(milliseconds: 16));

    expect(first.offset, 0);
    expect(second.offset, secondEnd);
  });
}
