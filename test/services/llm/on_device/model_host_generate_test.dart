import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';

import '../../../helpers/llm/fake_local_llm_runtime.dart';

import 'package:freelexity/services/llm/on_device/model_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;

  setUp(() {
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
  });

  test('generate loads the model on demand and passes the prompt', () async {
    final reply = await host.generate(
      modelPath: '/models/a.gguf',
      system: 'sys',
      user: 'usr',
      maxTokens: 64,
    );

    expect(reply, 'On-device summary.');
    expect(runtime.events, ['load /models/a.gguf', 'generate']);
    expect(runtime.lastSystem, 'sys');
    expect(runtime.lastUser, 'usr');
    expect(runtime.lastMaxTokens, 64);
    expect(runtime.lastTemperature, 0.2);
    expect(host.isGenerating, isFalse);
  });

  test('operations run one at a time in call order', () async {
    runtime.loadGate = Completer<void>();

    final first = host.load('/models/a.gguf');
    final second = host.generate(
      modelPath: '/models/b.gguf',
      system: 's',
      user: 'u',
      maxTokens: 8,
    );
    final third = host.unload();
    await Future<void>.delayed(Duration.zero);
    expect(runtime.events, ['load /models/a.gguf']);

    runtime.loadGate!.complete();
    await Future.wait([first, second, third]);

    expect(runtime.events, [
      'load /models/a.gguf',
      'unload /models/a.gguf',
      'load /models/b.gguf',
      'generate',
      'unload /models/b.gguf',
    ]);
    expect(host.state, ModelLoadState.unloaded);
  });
}
