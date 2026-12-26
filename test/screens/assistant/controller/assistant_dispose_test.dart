import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('closes the mic and ignores late events', () async {
    await listen();

    controller.dispose();
    await pumpEventQueue();

    expect(input.cancelCalls, 1);
    input.say('late');
    input.level(0.5);
    input.end();
    await pumpEventQueue();
  });

  test('stops speaking', () async {
    await askAndWaitForAnswer('capital of France');

    controller.dispose();
    await pumpEventQueue();

    expect(output.stopCalls, 1);
  });
}
