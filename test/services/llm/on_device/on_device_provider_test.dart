import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/services/llm/on_device/device_conditions.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:freelexity/services/llm/on_device/on_device_provider.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/fake_local_llm_runtime.dart';
import '../../../helpers/l10n.dart';

/// The phone's temperature and battery, as the test sets them.
class _Conditions extends DeviceConditionsReader {
  _Conditions(this.now);

  DeviceConditions now;

  @override
  Future<DeviceConditions> read() async => now;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late String modelPath;
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('on_device_provider_test');
    modelPath = p.join(dir.path, 'Llama-3.2-1B-Instruct-Q4_K_M.gguf');
    await File(modelPath).writeAsBytes([0x47, 0x47, 0x55, 0x46]);
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test('summarizes with the selected model and the shared prompt', () async {
    final provider = OnDeviceProvider(modelPath: modelPath, host: host);

    final summary = await provider.summarize(
      content: 'page text',
      query: 'what is gguf',
    );

    expect(summary, 'On-device summary.');
    expect(runtime.loadedPath, modelPath);
    expect(runtime.lastSystem, SummarizationPrompt.system);
    expect(runtime.lastUser, 'Query: what is gguf\nContent: page text');
    expect(runtime.lastMaxTokens, 512);
  });

  test('complete runs any prompt on the selected model', () async {
    runtime.reply = '<think>hmm</think> 1. Why?';
    final provider = OnDeviceProvider(modelPath: modelPath, host: host);

    final reply = await provider.complete(
      system: 'Suggest questions.',
      user: 'Query: q',
      maxTokens: 160,
    );

    expect(reply, '1. Why?');
    expect(runtime.lastSystem, 'Suggest questions.');
    expect(runtime.lastUser, 'Query: q');
    expect(runtime.lastMaxTokens, 160);
  });

  test('complete needs a selected model too', () async {
    final provider = OnDeviceProvider(modelPath: null, host: host);

    await expectLater(
      provider.complete(system: 's', user: 'u'),
      throwsA(isA<SummarizationException>()),
    );
  });

  test('says a 32-bit phone cannot run models, without loading one', () async {
    final provider = OnDeviceProvider(
      modelPath: modelPath,
      host: host,
      supported: false,
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      throwsA(
        isA<SummarizationException>().having(
          (e) => e.message,
          'message',
          L10n.current.onDeviceUnsupportedCpu,
        ),
      ),
    );
    await expectLater(
      provider.complete(system: 's', user: 'u'),
      throwsA(isA<SummarizationException>()),
    );
    expect(runtime.loadedPath, isNull);
  });

  group('temperature and battery', () {
    OnDeviceProvider provider(DeviceConditions now) => OnDeviceProvider(
      modelPath: modelPath,
      host: host,
      conditions: _Conditions(now),
    );

    test('runs at full length on a cool, charged phone', () async {
      await provider(const DeviceConditions(batteryLevel: 80))
          .summarize(content: 'c', query: 'q');

      expect(runtime.lastMaxTokens, 512);
    });

    for (final (why, now) in [
      ('warm', const DeviceConditions(thermal: ThermalStatus.moderate)),
      ('saving battery', const DeviceConditions(batterySaver: true)),
      ('low on battery', const DeviceConditions(batteryLevel: 15)),
    ]) {
      test('writes half as much on a phone that is $why', () async {
        await provider(now).summarize(content: 'c', query: 'q');
        expect(runtime.lastMaxTokens, 256);

        await provider(now).complete(system: 's', user: 'u', maxTokens: 160);
        expect(runtime.lastMaxTokens, 80);
      });
    }

    test('a low battery that is charging is fine', () async {
      await provider(const DeviceConditions(batteryLevel: 10, charging: true))
          .summarize(content: 'c', query: 'q');

      expect(runtime.lastMaxTokens, 512);
    });

    test('does not run on a phone that throttles for heat', () async {
      useLocale('fr');

      await expectLater(
        provider(const DeviceConditions(thermal: ThermalStatus.severe))
            .summarize(content: 'c', query: 'q'),
        throwsA(
          isA<SummarizationException>().having(
            (e) => e.message,
            'message',
            stringsFor('fr').onDeviceTooHot,
          ),
        ),
      );
      expect(runtime.events, isEmpty, reason: 'nothing was loaded or run');
    });
  });

  test('cuts long page text to fit the context window', () async {
    final provider = OnDeviceProvider(
      modelPath: modelPath,
      host: host,
      maxContentChars: 10,
    );

    await provider.summarize(content: 'x' * 50, query: 'q');

    expect(runtime.lastUser, 'Query: q\nContent: ${'x' * 10}');
  });

  test('strips reasoning from the reply', () async {
    runtime.reply = '<think>hmm</think>  Answer.';
    final provider = OnDeviceProvider(modelPath: modelPath, host: host);

    expect(await provider.summarize(content: 'c', query: 'q'), 'Answer.');
  });

  test('asks the user to pick a model when none is selected', () async {
    final provider = OnDeviceProvider(modelPath: null, host: host);

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      throwsA(
        isA<SummarizationException>().having(
          (e) => e.message,
          'message',
          contains('No on-device model'),
        ),
      ),
    );
    expect(runtime.events, isEmpty);
  });

  test('explains a selected model whose file is gone', () async {
    final provider = OnDeviceProvider(
      modelPath: p.join(dir.path, 'deleted.gguf'),
      host: host,
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      throwsA(
        isA<SummarizationException>().having(
          (e) => e.message,
          'message',
          contains('deleted.gguf is missing'),
        ),
      ),
    );
    expect(runtime.events, isEmpty);
  });

  test('rejects an empty reply', () async {
    runtime.reply = '   ';
    final provider = OnDeviceProvider(modelPath: modelPath, host: host);

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      throwsA(isA<SummarizationException>()),
    );
  });

  test('id names the model file so each model has its own cache', () {
    expect(
      OnDeviceProvider(modelPath: modelPath, host: host).id,
      'device:Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    );
    expect(OnDeviceProvider(modelPath: null, host: host).id, 'device:none');
    expect(
      OnDeviceProvider(modelPath: modelPath, fingerprint: '4-1', host: host).id,
      'device:Llama-3.2-1B-Instruct-Q4_K_M.gguf@4-1',
    );
  });

  test(
    'a different file under the same name gets another fingerprint',
    () async {
      final first = await OnDeviceProvider.fingerprintOf(modelPath);

      // Another GGUF imported under the same name.
      await File(modelPath).writeAsBytes(List.filled(64, 0x47));
      await File(modelPath)
          .setLastModified(DateTime.now().add(const Duration(minutes: 1)));
      final second = await OnDeviceProvider.fingerprintOf(modelPath);

      expect(first, isNotNull);
      expect(second, isNot(first));
      expect(
        await OnDeviceProvider.fingerprintOf('${dir.path}/missing.gguf'),
        isNull,
      );
    },
  );

  test('asks for a model in the app language', () async {
    useLocale('hi');
    final provider = OnDeviceProvider(modelPath: null, host: host);

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      throwsA(
        isA<SummarizationException>().having(
          (e) => e.message,
          'message',
          stringsFor('hi').onDeviceNoModel,
        ),
      ),
    );
  });
}
