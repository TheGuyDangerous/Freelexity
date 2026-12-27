import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/themed_app.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    service = FakeSearchService();
  });

  testWidgets('without a connection the thread stays and says why', (
    tester,
  ) async {
    await openLiveThread(tester, service);
    service.fail('jaguar');
    await tester.pumpAndSettle();

    expect(find.byType(ThreadScreen), findsOneWidget);
    expect(find.textContaining('Could not reach Google'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Answer'), findsNothing);
    expect(find.text('Related'), findsNothing);
  });

  testWidgets('a failed answer keeps its sources', (tester) async {
    await openLiveThread(tester, service);
    service.onDraft!(
      draft(sources: 5, summary: 'Jaguars are', model: 'Claude'),
    );
    await tester.pump();
    service.failWith('jaguar', const SummarizationException('No memory left.'));
    service.imageSearches.single.complete([]);
    await tester.pumpAndSettle();

    expect(find.text('Sources'), findsOneWidget);
    expect(find.text('No memory left.'), findsOneWidget);
    expect(find.text('Jaguars'), findsNothing);
    expect(find.byKey(const Key('answer-model')), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(service.queries, hasLength(2));
    expect(find.text('No memory left.'), findsNothing);
    await closeThread(tester);
  });

  testWidgets('a search that ends while the thread closes changes nothing', (
    tester,
  ) async {
    await tester.pumpWidget(themedApp(const Scaffold(body: Text('home'))));
    for (final hasFailed in [true, false]) {
      unawaited(
        Navigator.of(tester.element(find.text('home'))).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                ThreadScreen(query: 'jaguar', searchService: service),
          ),
        ),
      );
      await settleThread(tester);
      await tester.tap(find.byIcon(Iconsax.close_square));
      await tester.pump();
      hasFailed ? service.fail('jaguar') : service.answer('jaguar');
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('home'), findsOneWidget);
      expect(find.byType(ThreadScreen), findsNothing);
    }
  });
}
