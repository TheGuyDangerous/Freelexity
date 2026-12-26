import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_provider.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:freelexity/services/llm/on_device/on_device_provider.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:path/path.dart' as p;

void main() {
  test('builds the Claude provider', () async {
    final provider = await Summarizer.providerFor(
      const LlmSettings(provider: SummarizationProviderType.claude),
    );

    expect(provider, isA<ClaudeProvider>());
  });

  test('builds a local server provider from the server fields', () async {
    final provider = await Summarizer.providerFor(
      const LlmSettings(
        provider: SummarizationProviderType.localServer,
        serverEndpoint: 'http://10.0.0.2:1234/v1',
        serverModel: 'qwen',
        serverApiKey: 'key',
      ),
    );

    expect(provider, isA<LocalServerProvider>());
    final server = provider as LocalServerProvider;
    expect(server.endpoint, 'http://10.0.0.2:1234/v1');
    expect(server.model, 'qwen');
    expect(server.apiKey, 'key');
  });

  test('resolves the on-device model inside the model library', () async {
    final dir = await Directory.systemTemp.createTemp('summarizer_test');
    addTearDown(() => dir.delete(recursive: true));
    final store = ModelStore(directory: () async => dir);

    final selected = await Summarizer.providerFor(
      const LlmSettings(
        provider: SummarizationProviderType.onDevice,
        onDeviceModelFile: 'Llama.gguf',
      ),
      store: store,
    );
    final none = await Summarizer.providerFor(
      const LlmSettings(provider: SummarizationProviderType.onDevice),
      store: store,
    );

    expect(
      (selected as OnDeviceProvider).modelPath,
      p.join(dir.path, 'Llama.gguf'),
    );
    expect((none as OnDeviceProvider).modelPath, isNull);
  });

  test(
    'replacing the model file under its name changes the cache key',
    () async {
      final dir = await Directory.systemTemp.createTemp('summarizer_test');
      addTearDown(() => dir.delete(recursive: true));
      final store = ModelStore(directory: () async => dir);
      const settings = LlmSettings(
        provider: SummarizationProviderType.onDevice,
        onDeviceModelFile: 'Model.gguf',
      );
      final file = File(p.join(dir.path, 'Model.gguf'));
      await file.writeAsBytes([0x47, 0x47, 0x55, 0x46]);
      final before = (await Summarizer.providerFor(settings, store: store)).id;

      await file.writeAsBytes(List.filled(2048, 0x47));
      await file.setLastModified(
        DateTime.now().add(const Duration(minutes: 1)),
      );
      final after = (await Summarizer.providerFor(settings, store: store)).id;

      expect(before, startsWith('device:Model.gguf@'));
      expect(after, isNot(before));
    },
  );
}
