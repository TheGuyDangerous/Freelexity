import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

import '../../../helpers/fake_local_llm_runtime.dart';

void main() {
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;

  setUp(() {
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
  });

  test('starts with nothing loaded and does not create the runtime', () {
    var created = 0;
    final lazy = OnDeviceModelHost(createRuntime: () {
      created++;
      return runtime;
    });

    expect(lazy.state, ModelLoadState.unloaded);
    expect(lazy.modelPath, isNull);
    expect(created, 0);
  });

  test('loads a model with the host context size', () async {
    final small =
        OnDeviceModelHost(createRuntime: () => runtime, contextSize: 1024);

    await small.load('/models/a.gguf');

    expect(small.state, ModelLoadState.loaded);
    expect(small.isLoaded('/models/a.gguf'), isTrue);
    expect(runtime.loadedPath, '/models/a.gguf');
    expect(runtime.lastContextSize, 1024);
  });

  test('reports the loading state while a load runs', () async {
    runtime.loadGate = Completer<void>();
    final states = <ModelLoadState>[];
    host.addListener(() => states.add(host.state));

    final loading = host.load('/models/a.gguf');
    await Future<void>.delayed(Duration.zero);
    expect(host.state, ModelLoadState.loading);
    expect(host.modelPath, '/models/a.gguf');

    runtime.loadGate!.complete();
    await loading;
    expect(states, [ModelLoadState.loading, ModelLoadState.loaded]);
  });

  test('switching models unloads the previous one first', () async {
    await host.load('/models/a.gguf');
    await host.load('/models/b.gguf');

    expect(runtime.events, [
      'load /models/a.gguf',
      'unload /models/a.gguf',
      'load /models/b.gguf'
    ]);
    expect(host.isLoaded('/models/b.gguf'), isTrue);
  });

  test('loading the loaded model again does nothing', () async {
    await host.load('/models/a.gguf');
    await host.load('/models/a.gguf');

    expect(runtime.events, ['load /models/a.gguf']);
  });

  test('unload frees the model', () async {
    await host.load('/models/a.gguf');
    await host.unload();

    expect(host.state, ModelLoadState.unloaded);
    expect(host.modelPath, isNull);
    expect(runtime.loadedPath, isNull);
  });

  test('a failed load is reported and can be retried', () async {
    runtime.loadError = Exception('unsupported GGUF architecture');

    await expectLater(
      host.load('/models/bad.gguf'),
      throwsA(isA<SummarizationException>().having((e) => e.message, 'message',
          'Could not load bad.gguf: unsupported GGUF architecture')),
    );
    expect(host.state, ModelLoadState.failed);
    expect(host.error, 'unsupported GGUF architecture');

    runtime.loadError = null;
    await host.load('/models/bad.gguf');
    expect(host.state, ModelLoadState.loaded);
  });

  test('a runtime that cannot start is reported, not thrown raw', () async {
    final broken = OnDeviceModelHost(
        createRuntime: () => throw StateError('libllamadart.so not found'));

    await expectLater(
      broken.load('/models/a.gguf'),
      throwsA(isA<SummarizationException>()
          .having((e) => e.message, 'message', contains('libllamadart.so'))),
    );
    expect(broken.state, ModelLoadState.failed);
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

  test('generate failures become SummarizationExceptions', () async {
    runtime.generateError = StateError('context full');

    await expectLater(
      host.generate(
          modelPath: '/models/a.gguf', system: 's', user: 'u', maxTokens: 8),
      throwsA(isA<SummarizationException>().having((e) => e.message, 'message',
          contains('failed while summarizing: context full'))),
    );
    expect(host.isGenerating, isFalse);
  });

  test('operations run one at a time in call order', () async {
    runtime.loadGate = Completer<void>();

    final first = host.load('/models/a.gguf');
    final second = host.generate(
        modelPath: '/models/b.gguf', system: 's', user: 'u', maxTokens: 8);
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
