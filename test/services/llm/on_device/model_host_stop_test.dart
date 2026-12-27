import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/model_writer.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';

import '../../../helpers/llm/fake_local_llm_runtime.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;

  setUp(() {
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
  });

  Future<String> write() => host.generate(
    modelPath: '/models/a.gguf',
    system: 's',
    user: 'u',
    maxTokens: 8,
  );

  test('a new question stops what is written and what waits', () async {
    runtime.generateGate = Completer<void>();
    final written = expectLater(
      write(),
      throwsA(isA<AnswerStoppedException>()),
    );
    final waiting = expectLater(
      write(),
      throwsA(isA<AnswerStoppedException>()),
    );
    await pumpEventQueue();

    host.stopWriting();
    runtime.generateGate = null;

    expect(await write(), 'On-device summary.');
    await written;
    await waiting;
    expect(runtime.events, [
      'load /models/a.gguf',
      'generate',
      'stop',
      'generate',
    ]);
  });

  test('warming up loads the model and reads the fixed prompt once', () async {
    await host.warmUp('/models/a.gguf', system: 'fixed');
    await host.warmUp('/models/a.gguf', system: 'fixed');

    expect(runtime.events, ['load /models/a.gguf', 'generate']);
    expect(runtime.lastSystem, 'fixed');
    expect(runtime.lastMaxTokens, 1);

    await write();
    await host.warmUp('/models/a.gguf', system: 'fixed');
    expect(runtime.lastSystem, 'fixed', reason: 'another prompt was read');
  });
}
