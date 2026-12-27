import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:freelexity/widgets/thread/images/image_section.dart';
import 'package:freelexity/widgets/thread/images/image_section_skeleton.dart';
import 'package:freelexity/widgets/thread/questions/related_question_skeleton.dart';
import 'package:freelexity/widgets/thread/questions/related_question_tile.dart';
import 'package:freelexity/widgets/thread/sources/source_card.dart';
import 'package:freelexity/widgets/thread/sources/source_card_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/live_thread.dart';
import '../../../helpers/thread/slow_related_questions.dart';

void main() {
  late FakeSearchService service;
  late SlowRelatedQuestions related;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    service = FakeSearchService();
    related = SlowRelatedQuestions();
  });

  testWidgets('the open sources panel shimmers for those still to come', (
    tester,
  ) async {
    await openLiveThread(tester, service);
    await tester.tap(find.text('Sources'));
    await settleThread(tester);
    expect(find.byType(SourceCard), findsNothing);
    expect(find.byType(SourceCardSkeleton), findsWidgets);

    service.onDraft!(draft(sources: 1));
    await settleThread(tester);
    expect(find.text('Page 0'), findsOneWidget);
    expect(find.byType(SourceCardSkeleton), findsWidgets);

    service.onStage!(SearchStage.summarizing);
    await settleThread(tester);
    expect(find.byType(SourceCard), findsOneWidget);
    expect(find.byType(SourceCardSkeleton), findsNothing);
    await closeThread(tester);
  });

  testWidgets('images are asked for only once the answer has started', (
    tester,
  ) async {
    await openLiveThread(tester, service);
    service.onDraft!(draft(sources: 2));
    await settleThread(tester);
    expect(find.byType(ImageSectionSkeleton), findsOneWidget);
    expect(service.imageSearches, isEmpty);

    service.onDraft!(draft(sources: 2, summary: 'Jaguars are'));
    service.onDraft!(draft(sources: 2, summary: 'Jaguars are cats'));
    await settleThread(tester);
    service.imageSearches.single.complete([
      {'url': 'https://img.example/a.jpg'},
    ]);
    await settleThread(tester);
    expect(find.byType(ImageSectionSkeleton), findsNothing);
    expect(find.byType(ImageSection), findsOneWidget);
    await closeThread(tester);
  });

  testWidgets('related questions shimmer until they are there', (tester) async {
    await openLiveThread(tester, service, relatedQuestions: related);
    expect(find.byType(RelatedQuestionSkeleton), findsNWidgets(4));

    service.onDraft!({
      ...draft(),
      'relatedQuestions': ['How fast is it?'],
    });
    await settleThread(tester);
    expect(find.text('How fast is it?'), findsOneWidget);
    expect(find.byType(RelatedQuestionSkeleton), findsNWidgets(3));
    final first = find.byType(RelatedQuestionTile).first;
    expect(tester.widget<RelatedQuestionTile>(first).onTap, isNull);

    service.answer('jaguar');
    await settleThread(tester);
    expect(tester.widget<RelatedQuestionTile>(first).onTap, isNotNull);
    related.onFound!(['How fast is it?', 'What does it eat?']);
    await settleThread(tester);
    expect(find.byType(RelatedQuestionSkeleton), findsNWidgets(2));

    related.reply.complete(['How fast is it?', 'Where does it live?']);
    await settleThread(tester);
    expect(find.text('Where does it live?'), findsOneWidget);
    expect(find.byType(RelatedQuestionSkeleton), findsNothing);
    await closeThread(tester);
  });
}
