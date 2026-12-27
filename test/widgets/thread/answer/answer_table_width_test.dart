import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/answer/answer_table_width.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (what, columns, scale, scrolls) in [
    ('three columns fit a phone', 3, 1.0, false),
    ('five columns scroll', 5, 1.0, true),
    ('three columns in large text scroll', 3, 2.0, true),
  ]) {
    testWidgets(what, (tester) async {
      late TableColumnWidth width;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(393, 852),
            textScaler: TextScaler.linear(scale),
          ),
          child: Builder(
            builder: (context) {
              final row = '|${' a |' * columns}';
              width = answerTableWidth(context, 'Text | here\n$row');
              return const SizedBox();
            },
          ),
        ),
      );

      expect(width is FixedColumnWidth, scrolls);
    });
  }
}
