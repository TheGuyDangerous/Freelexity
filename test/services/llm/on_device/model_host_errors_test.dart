import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/model_loader.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/llm/fake_local_llm_runtime.dart';

void main() {
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;

  setUp(() {
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
  });

  test('a failed load is reported and can be retried', () async {
    runtime.loadError = Exception('unsupported GGUF architecture');

    await expectLater(
      host.load('/models/bad.gguf'),
      failsWith('Could not load bad.gguf: unsupported GGUF architecture'),
    );
    expect(host.state, ModelLoadState.failed);
    expect(host.error, 'unsupported GGUF architecture');

    runtime.loadError = null;
    await host.load('/models/bad.gguf');
    expect(host.state, ModelLoadState.loaded);
  });

  test('a runtime that cannot start is reported, not thrown raw', () async {
    final broken = OnDeviceModelHost(
      createRuntime: () => throw StateError('libllamadart.so not found'),
    );

    await expectLater(
      broken.load('/models/a.gguf'),
      failsWith(contains('libllamadart.so')),
    );
    expect(broken.state, ModelLoadState.failed);
  });

  test('an answer that got too long ends with a whole sentence', () async {
    runtime
      ..reply = 'It is a cat. It ru'
      ..isCutOff = true;

    final reply = await host.generate(
      modelPath: '/models/a.gguf',
      system: 's',
      user: 'u',
      maxTokens: 8,
    );

    expect(reply, 'It is a cat. …');
  });

  test('generate failures become SummarizationExceptions', () async {
    runtime.generateError = StateError('context full');

    await expectLater(
      host.generate(
        modelPath: '/models/a.gguf',
        system: 's',
        user: 'u',
        maxTokens: 8,
      ),
      failsWith(contains('failed while summarizing: context full')),
    );
    expect(host.isGenerating, isFalse);
  });
}
