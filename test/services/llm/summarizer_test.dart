import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq_provider.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/local_server_provider.dart';
import 'package:freelexity/services/llm/on_device/model_store.dart';
import 'package:freelexity/services/llm/on_device/on_device_provider.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

class _CountingProvider implements SummarizationProvider {
  _CountingProvider(this.id, {this.fail = false});

  @override
  final String id;
  final bool fail;
  int calls = 0;

  @override
  String get displayName => id;

  @override
  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    calls++;
    if (fail) throw const SummarizationException('model offline');
    return '$id summary #$calls of "$query"';
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('summarize', () {
    late Map<SummarizationProviderType, _CountingProvider> providers;
    late List<LlmSettings> seen;

    Summarizer summarizer() => Summarizer(
      createProvider: (settings) async {
        seen.add(settings);
        return providers[settings.provider]!;
      },
    );

    setUp(() {
      providers = {
        SummarizationProviderType.groq: _CountingProvider('groq:test'),
        SummarizationProviderType.localServer: _CountingProvider('server:test'),
        SummarizationProviderType.onDevice: _CountingProvider('device:test'),
      };
      seen = [];
    });

    test('uses the provider chosen in settings, with no Groq key', () async {
      SharedPreferences.setMockInitialValues({
        LlmSettingsStore.providerKey: 'onDevice',
        LlmSettingsStore.onDeviceModelKey: 'model.gguf',
      });

      final summary = await summarizer().summarize(
        content: 'page',
        query: 'offline?',
      );

      expect(summary, 'device:test summary #1 of "offline?"');
      expect(seen.single.onDeviceModelFile, 'model.gguf');
      expect(providers[SummarizationProviderType.groq]!.calls, 0);
    });

    test('serves a repeated summary from the cache', () async {
      SharedPreferences.setMockInitialValues({
        LlmSettingsStore.providerKey: 'localServer',
      });

      final first = await summarizer().summarize(content: 'page', query: 'q');
      final second = await summarizer().summarize(content: 'page', query: 'q');
      final changedPage = await summarizer().summarize(
        content: 'new page',
        query: 'q',
      );

      final server = providers[SummarizationProviderType.localServer]!;
      expect(second, first);
      expect(changedPage, isNot(first));
      expect(server.calls, 2);
    });

    test(
      'switching provider does not reuse another model\'s summary',
      () async {
        SharedPreferences.setMockInitialValues({
          LlmSettingsStore.providerKey: 'groq',
        });
        await summarizer().summarize(content: 'page', query: 'q');

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(LlmSettingsStore.providerKey, 'onDevice');
        final summary = await summarizer().summarize(
          content: 'page',
          query: 'q',
        );

        expect(summary, startsWith('device:test'));
      },
    );

    test('a summary in another language is written again', () async {
      SharedPreferences.setMockInitialValues({
        LlmSettingsStore.providerKey: 'localServer',
      });
      await summarizer().summarize(content: 'page', query: 'q');

      useLocale('es');
      await summarizer().summarize(content: 'page', query: 'q');
      await summarizer().summarize(content: 'page', query: 'q');

      expect(
        providers[SummarizationProviderType.localServer]!.calls,
        2,
        reason: 'one in English, one in Spanish, then from the cache',
      );
    });

    test('incognito mode neither reads nor writes the cache', () async {
      SharedPreferences.setMockInitialValues({
        LlmSettingsStore.providerKey: 'localServer',
        'incognitoMode': true,
      });

      await summarizer().summarize(content: 'page', query: 'q');
      await summarizer().summarize(content: 'page', query: 'q');

      expect(providers[SummarizationProviderType.localServer]!.calls, 2);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('summaryCache'), isNull);
    });

    test('failures reach the caller and are not cached', () async {
      SharedPreferences.setMockInitialValues({
        LlmSettingsStore.providerKey: 'localServer',
      });
      providers[SummarizationProviderType.localServer] = _CountingProvider(
        'server:test',
        fail: true,
      );

      for (var i = 0; i < 2; i++) {
        await expectLater(
          summarizer().summarize(content: 'page', query: 'q'),
          throwsA(isA<SummarizationException>()),
        );
      }
      expect(providers[SummarizationProviderType.localServer]!.calls, 2);
    });
  });

  group('providerFor', () {
    test('builds the Groq provider', () async {
      final provider = await Summarizer.providerFor(const LlmSettings());

      expect(provider, isA<GroqProvider>());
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
        final before = (await Summarizer.providerFor(
          settings,
          store: store,
        )).id;

        // The user imports another GGUF that has the same file name.
        await file.writeAsBytes(List.filled(2048, 0x47));
        await file.setLastModified(
          DateTime.now().add(const Duration(minutes: 1)),
        );
        final after = (await Summarizer.providerFor(settings, store: store)).id;

        expect(before, startsWith('device:Model.gguf@'));
        expect(after, isNot(before));
      },
    );
  });
}
