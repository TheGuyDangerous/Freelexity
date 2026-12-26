import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/services/quick_actions/quick_action_source.dart';
import 'package:home_widget/home_widget.dart';

import '../../helpers/home_widget/fake_home_widget_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(HomeWidget.debugResetLaunches);
  tearDown(FakeHomeWidgetPlatform.uninstall);

  test('starts with the action the app was launched with', () async {
    FakeHomeWidgetPlatform(initialUri: 'freelexity://camera').install();

    final first = await const HomeWidgetQuickActionSource().launches().first;

    expect(first, QuickAction.camera);
  });

  test('emits an action for every widget tap while the app runs', () async {
    final platform = FakeHomeWidgetPlatform()..install();
    final actions = <QuickAction>[];
    final subscription = const HomeWidgetQuickActionSource().launches().listen(
      actions.add,
    );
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
    final subscription = const HomeWidgetQuickActionSource().launches().listen(
      actions.add,
    );
    await platform.listening;

    platform.tap('freelexity://settings');
    platform.tap('freelexity://voice');
    await pumpEventQueue();

    expect(actions, [QuickAction.voice]);
    await subscription.cancel();
  });
}
