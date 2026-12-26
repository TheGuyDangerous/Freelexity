import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/quick_actions/quick_action_router.dart';
import 'package:freelexity/widgets/quick_actions/quick_action_dispatcher.dart';

void main() {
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
}
