import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/thread_section_widget.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/settings/fake_apis.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({'enableImageSearch': false});
    service = FakeSearchService();
    mockTtsChannel();
  });

  testWidgets('related questions wait until the running search is done', (
    tester,
  ) async {
    await pumpFollowUpThread(tester, service, related: ['first', 'second']);

    await tester.tap(find.text('first'));
    await tester.pump();
    await tester.tap(find.text('second'));
    await tester.pump();
    expect(service.queries, ['first']);
    service.answer('first');
    await tester.pumpAndSettle();
    expect(inSection('first', 'Answer to first'), findsOneWidget);

    await tapAndAnswer(tester, service, 'second');
    expect(inSection('second', 'Answer to second'), findsOneWidget);
  });

  testWidgets('late related questions stay with the question they are for', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'enableImageSearch': false,
      'groqApiKey': 'key',
    });
    final replies = <Completer<http.Response>>[];
    final client = MockClient((_) {
      replies.add(Completer());
      return replies.last.future;
    });

    await http.runWithClient(() async {
      await pumpFollowUpThread(tester, service, related: ['first', 'second']);
      for (final query in ['first', 'second']) {
        await tapAndAnswer(tester, service, query);
      }
      replies[0].complete(groqReply({'content': 'more about first?'}));
      replies[1].complete(groqReply({'content': 'more about second?'}));
      await settleThread(tester);
    }, () => client);

    expect(inSection('first', 'more about first?'), findsOneWidget);
    expect(inSection('second', 'more about second?'), findsOneWidget);
    expect(find.text('more about first?'), findsOneWidget);
  });

  testWidgets('late images stay with the question they are for', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpFollowUpThread(tester, service, related: ['first', 'second']);
    for (final query in ['first', 'second']) {
      await tapAndAnswer(tester, service, query);
    }
    List<String?>? images(String query) => tester
        .widget<ThreadSectionWidget>(sectionOf(query))
        .section
        .images
        ?.map((image) => image['url'])
        .toList();

    service.imageSearches[0].complete([
      {'url': 'https://example.com/first.png'},
    ]);
    await settleThread(tester);
    expect(images('first'), ['https://example.com/first.png']);
    expect(images('second'), isNull);

    service.imageSearches[1].complete([]);
    await settleThread(tester);
    expect(images('first'), ['https://example.com/first.png']);
    expect(images('second'), isEmpty);
  });
}
