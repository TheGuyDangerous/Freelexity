import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/thread_part.dart';
import 'package:freelexity/models/thread_section.dart';
import 'package:freelexity/widgets/common/skeleton/skeleton_line.dart';
import 'package:freelexity/widgets/thread/answer/answer_body.dart';
import 'package:freelexity/widgets/thread/sources/source_details_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/l10n/l10n.dart';

void main() {
  var continued = 0;
  setUp(() => continued = 0);

  Future<void> show(WidgetTester tester, ThreadSection section) =>
      tester.pumpWidget(
        localizedApp(
          home: Scaffold(
            body: AnswerBody(
              section: section,
              onRetry: () {},
              onContinue: () => continued++,
            ),
          ),
        ),
      );

  testWidgets('a source mark opens its source', (tester) async {
    await show(
      tester,
      ThreadSection(
        query: 'q',
        summary: 'Big cats [2].',
        searchResults: const [
          {'title': 'First', 'url': 'https://one.example'},
          {'title': 'Second', 'url': 'https://two.example'},
        ],
      ),
    );

    await tester.tapOnText(find.textRange.ofSubstring('[2]'));
    await tester.pumpAndSettle();

    final sheet = tester.widget<SourceDetailsSheet>(
      find.byType(SourceDetailsSheet),
    );
    expect(sheet.source['title'], 'Second');
  });

  testWidgets('only a finished, cut-off answer can go on', (tester) async {
    await show(tester, ThreadSection(query: 'q', summary: 'All of it.'));
    expect(find.text('Continue'), findsNothing);

    final section = ThreadSection(query: 'q', summary: 'Half of it. …');
    await show(tester, section);
    await tester.tap(find.text('Continue'));
    expect(continued, 1);

    section.loading.add(ThreadPart.answer);
    section.cutOffSummary = section.summary;
    await show(tester, section);
    expect(find.text('Continue'), findsNothing);
    expect(find.byType(SkeletonLine), findsNWidgets(2));
  });

  testWidgets('says why it could not go on', (tester) async {
    await show(
      tester,
      ThreadSection(query: 'q', summary: 'Half of it. …')..problem = 'Busy.',
    );

    expect(find.text('Half of it. …'), findsOneWidget);
    expect(find.text('Busy.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(continued, 1);
  });
}
