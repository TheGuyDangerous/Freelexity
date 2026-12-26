import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';

import '../../../helpers/llm/fake_local_llm_runtime.dart';

import 'package:freelexity/services/llm/on_device/model_loader.dart';

void main() {
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;

  setUp(() {
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
  });

  test('starts with nothing loaded and does not create the runtime', () {
    var created = 0;
    final lazy = OnDeviceModelHost(
      createRuntime: () {
        created++;
        return runtime;
      },
    );

    expect(lazy.state, ModelLoadState.unloaded);
    expect(lazy.modelPath, isNull);
    expect(created, 0);
  });

  test('loads a model with the host context size', () async {
    final small = OnDeviceModelHost(
      createRuntime: () => runtime,
      contextSize: 1024,
    );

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
      'load /models/b.gguf',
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
}
