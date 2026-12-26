import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_host.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_listener.dart';

import 'fakes.dart';

/// A stand-in for HomeScreen: a library tab and a search tab, and the host
/// switching to the search tab on every action, as HomeScreen does.
class _FakeHome extends StatefulWidget {
  const _FakeHome({required this.source, required this.log});

  final FakeQuickActionSource source;
  final List<String> log;

  @override
  State<_FakeHome> createState() => _FakeHomeState();
}

class _FakeHomeState extends State<_FakeHome> {
  bool showSearch = false;

  @override
  Widget build(BuildContext context) {
    return QuickActionHost(
      source: widget.source,
      imageSearch: fakeImageSearch(),
      onAction: (action) {
        widget.log.add('onAction ${action.name}');
        setState(() => showSearch = true);
      },
      child: Scaffold(
        body: showSearch
            ? QuickActionListener(
                onFocusSearch: () => widget.log.add('focus'),
                onStartVoice: () => widget.log.add('voice'),
                onQuery: (query) => widget.log.add('query $query'),
                child: const Text('Search tab'),
              )
            : TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('Thread')),
                  ),
                ),
                child: const Text('Library tab'),
              ),
      ),
    );
  }
}

void main() {
  late FakeQuickActionSource source;
  late List<String> log;

  setUp(() {
    source = FakeQuickActionSource();
    log = [];
  });

  Future<void> pumpHome(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: _FakeHome(source: source, log: log),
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

  group('QuickActionDispatcher', () {
    test('keeps the latest action until it is taken once', () {
      final dispatcher = QuickActionDispatcher();
      var notified = 0;
      dispatcher.addListener(() => notified++);

      dispatcher.dispatch(QuickAction.camera);
      dispatcher.dispatch(QuickAction.gallery);

      expect(notified, 2);
      expect(dispatcher.pending, QuickAction.gallery);
      expect(dispatcher.takePending(), QuickAction.gallery);
      expect(dispatcher.takePending(), isNull);
      dispatcher.dispose();
    });
  });
}
