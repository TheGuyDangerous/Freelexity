import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home_widget/fake_quick_action_source.dart';
import '../../helpers/home_widget/quick_action_home.dart';

void main() {
  late FakeQuickActionSource source;
  late List<String> log;
  setUp(() {
    source = FakeQuickActionSource();
    log = [];
  });
  Future<void> pumpHome(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: FakeHome(source: source, log: log),
    ),
  );
  Future<void> send(WidgetTester tester, QuickAction action) async {
    source.send(action);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('listens to the source while it is on screen', (tester) async {
    await pumpHome(tester);
    expect(source.controller.hasListener, isTrue);

    await tester.pumpWidget(const SizedBox());

    expect(source.controller.hasListener, isFalse);
  });

  testWidgets(
    'shows the search tab and runs the action there once it is built',
    (tester) async {
      await pumpHome(tester);
      expect(find.text('Library tab'), findsOneWidget);

      await send(tester, QuickAction.search);

      expect(find.text('Search tab'), findsOneWidget);
      expect(log, ['onAction search', 'focus']);
    },
  );

  testWidgets('runs every later action on the search tab once', (tester) async {
    await pumpHome(tester);

    await send(tester, QuickAction.search);
    await send(tester, QuickAction.voice);
    await send(tester, QuickAction.search);

    expect(log, [
      'onAction search',
      'focus',
      'onAction voice',
      'voice',
      'onAction search',
      'focus',
    ]);
  });

  testWidgets('closes screens pushed over the home screen', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Library tab'));
    await tester.pumpAndSettle();
    expect(find.text('Thread'), findsOneWidget);

    await send(tester, QuickAction.voice);
    await tester.pumpAndSettle();

    expect(find.text('Thread'), findsNothing);
    expect(find.text('Search tab'), findsOneWidget);
    expect(log, ['onAction voice', 'voice']);
  });

  testWidgets('keeps going after the source reports an error', (tester) async {
    await pumpHome(tester);

    source.controller.addError(Exception('channel broke'));
    await tester.pump();
    await send(tester, QuickAction.search);

    expect(tester.takeException(), isNull);
    expect(log, ['onAction search', 'focus']);
  });
}
