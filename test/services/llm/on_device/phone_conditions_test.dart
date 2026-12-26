import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/device_conditions.dart';
import 'package:freelexity/services/llm/on_device/on_device_provider.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/on_device_phone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OnDevicePhone phone;
  const warm = DeviceConditions(thermal: ThermalStatus.moderate);
  const saving = DeviceConditions(batterySaver: true);
  const hot = DeviceConditions(thermal: ThermalStatus.severe);

  Future<String> ask(OnDeviceProvider provider) =>
      provider.summarize(content: '[1] a: b', query: 'how do bees make honey');

  setUp(() async => phone = await OnDevicePhone.create());

  tearDown(() => phone.delete());

  test('asks for a shorter answer and never cuts one', () async {
    await ask(phone.providerIn(DeviceConditions.unknown));
    expect(phone.runtime.lastUser, contains('point by point'));

    for (final now in [warm, saving]) {
      await ask(phone.providerIn(now));
      expect(phone.runtime.lastUser, contains('one to three full sentences'));
      expect(phone.runtime.lastMaxTokens, 1100);
    }
  });

  test('does not run on a phone that throttles for heat', () async {
    useLocale('fr');

    await expectLater(
      ask(phone.providerIn(hot)),
      failsWith(stringsFor('fr').onDeviceTooHot),
    );
    expect(phone.runtime.events, isEmpty, reason: 'nothing was loaded or run');
  });

  test('says so when nothing it wrote is in the results', () async {
    phone.runtime.reply = 'It was in 1955.';

    expect(await ask(phone.provider), stringsFor('en').answerNotFound);
  });
}
