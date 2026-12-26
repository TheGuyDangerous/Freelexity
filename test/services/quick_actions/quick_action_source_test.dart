import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/services/quick_actions/quick_action_source.dart';
import 'package:home_widget/home_widget.dart';

/// Stands in for the Android side of `home_widget`: the URI the app was
/// launched with and a sink for taps while it runs.
class FakeHomeWidgetPlatform {
  FakeHomeWidgetPlatform({this.initialUri});

  String? initialUri;
  MockStreamHandlerEventSink? _taps;
  final _listening = Completer<void>();

  Future<void> get listening => _listening.future;

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('home_widget'), (
      call,
    ) async {
      if (call.method == 'initiallyLaunchedFromHomeWidget') return initialUri;
      return null;
    });
    messenger.setMockStreamHandler(
      const EventChannel('home_widget/updates'),
      MockStreamHandler.inline(
        onListen: (_, events) {
          _taps = events;
          if (!_listening.isCompleted) _listening.complete();
        },
        onCancel: (_) => _taps = null,
      ),
    );
  }

  void tap(String uri) => _taps!.success(uri);

  static void uninstall() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      null,
    );
    messenger.setMockStreamHandler(
      const EventChannel('home_widget/updates'),
      null,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(HomeWidget.debugResetLaunches);
  tearDown(FakeHomeWidgetPlatform.uninstall);

  group('HomeWidgetQuickActionSource', () {
    test('starts with the action the app was launched with', () async {
      FakeHomeWidgetPlatform(initialUri: 'freelexity://camera').install();

      final first = await const HomeWidgetQuickActionSource().launches().first;

      expect(first, QuickAction.camera);
    });

    test('emits an action for every widget tap while the app runs', () async {
      final platform = FakeHomeWidgetPlatform()..install();
      final actions = <QuickAction>[];
      final subscription = const HomeWidgetQuickActionSource()
          .launches()
          .listen(actions.add);
      await platform.listening;

      platform.tap('freelexity://voice');
      platform.tap('freelexity://search?focus=1');
      platform.tap('freelexity://gallery');
      await pumpEventQueue();

      expect(actions, [
        QuickAction.voice,
        QuickAction.search,
        QuickAction.gallery,
      ]);
      await subscription.cancel();
    });

    test('skips taps and launches that are not quick actions', () async {
      final platform = FakeHomeWidgetPlatform(initialUri: 'https://example.com')
        ..install();
      final actions = <QuickAction>[];
      final subscription = const HomeWidgetQuickActionSource()
          .launches()
          .listen(actions.add);
      await platform.listening;

      platform.tap('freelexity://settings');
      platform.tap('freelexity://voice');
      await pumpEventQueue();

      expect(actions, [QuickAction.voice]);
      await subscription.cancel();
    });
  });
}
