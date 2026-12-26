import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/speed/model_speed_store.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/llm/fake_local_llm_runtime.dart';

void main() {
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
  });

  test('keeps how fast each model writes', () async {
    runtime
      ..replyTokens = 42
      ..replyTime = const Duration(seconds: 5);

    await host.generate(
      modelPath: '/models/a.gguf',
      system: 's',
      user: 'u',
      maxTokens: 64,
    );

    expect(host.lastTokensPerSecond, closeTo(8.4, 1e-9));
    await pumpEventQueue();
    expect(await const ModelSpeedStore().all(), {'a.gguf': closeTo(8.4, 1e-9)});
  });

  test('times the whole call when the engine gives no time', () async {
    runtime.replyTokens = 10;

    await host.generate(
      modelPath: '/models/a.gguf',
      system: 's',
      user: 'u',
      maxTokens: 64,
    );

    expect(host.lastTokensPerSecond, greaterThan(0));
  });

  test('keeps nothing when the engine does not count tokens', () async {
    await host.generate(
      modelPath: '/models/a.gguf',
      system: 's',
      user: 'u',
      maxTokens: 64,
    );

    expect(host.lastTokensPerSecond, isNull);
    await pumpEventQueue();
    expect(await const ModelSpeedStore().all(), isEmpty);
  });
}
