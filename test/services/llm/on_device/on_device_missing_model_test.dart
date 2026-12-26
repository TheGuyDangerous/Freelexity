import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/services/llm/on_device/on_device_provider.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/app/failures.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/on_device_phone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OnDevicePhone phone;

  setUp(() async => phone = await OnDevicePhone.create());

  tearDown(() => phone.delete());

  test('complete needs a selected model too', () async {
    final provider = OnDeviceProvider(modelPath: null, host: phone.host);

    await expectLater(
      provider.complete(system: 's', user: 'u'),
      throwsA(isA<SummarizationException>()),
    );
  });

  test('says a 32-bit phone cannot run models, without loading one', () async {
    final provider = OnDeviceProvider(
      modelPath: phone.modelPath,
      host: phone.host,
      supported: false,
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(L10n.current.onDeviceUnsupportedCpu),
    );
    await expectLater(
      provider.complete(system: 's', user: 'u'),
      throwsA(isA<SummarizationException>()),
    );
    expect(phone.runtime.loadedPath, isNull);
  });

  test('asks the user to pick a model when none is selected', () async {
    final provider = OnDeviceProvider(modelPath: null, host: phone.host);

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(contains('No on-device model')),
    );
    expect(phone.runtime.events, isEmpty);
  });

  test('explains a selected model whose file is gone', () async {
    final provider = OnDeviceProvider(
      modelPath: p.join(phone.dir.path, 'deleted.gguf'),
      host: phone.host,
    );

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(contains('deleted.gguf is missing')),
    );
    expect(phone.runtime.events, isEmpty);
  });

  test('asks for a model in the app language', () async {
    useLocale('hi');
    final provider = OnDeviceProvider(modelPath: null, host: phone.host);

    await expectLater(
      provider.summarize(content: 'c', query: 'q'),
      failsWith(stringsFor('hi').onDeviceNoModel),
    );
  });
}
