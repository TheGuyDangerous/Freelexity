import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/device_conditions.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/on_device_phone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OnDevicePhone phone;

  setUp(() async => phone = await OnDevicePhone.create());

  tearDown(() => phone.delete());

  test('runs at full length on a cool, charged phone', () async {
    await phone
        .providerIn(const DeviceConditions(batteryLevel: 80))
        .summarize(content: 'c', query: 'q');

    expect(phone.runtime.lastMaxTokens, 512);
  });

  for (final (why, now) in [
    ('warm', const DeviceConditions(thermal: ThermalStatus.moderate)),
    ('saving battery', const DeviceConditions(batterySaver: true)),
    ('low on battery', const DeviceConditions(batteryLevel: 15)),
  ]) {
    test('writes half as much on a phone that is $why', () async {
      await phone.providerIn(now).summarize(content: 'c', query: 'q');
      expect(phone.runtime.lastMaxTokens, 256);

      await phone
          .providerIn(now)
          .complete(system: 's', user: 'u', maxTokens: 160);
      expect(phone.runtime.lastMaxTokens, 80);
    });
  }

  test('a low battery that is charging is fine', () async {
    await phone
        .providerIn(const DeviceConditions(batteryLevel: 10, charging: true))
        .summarize(content: 'c', query: 'q');

    expect(phone.runtime.lastMaxTokens, 512);
  });

  test('does not run on a phone that throttles for heat', () async {
    useLocale('fr');

    await expectLater(
      phone
          .providerIn(const DeviceConditions(thermal: ThermalStatus.severe))
          .summarize(content: 'c', query: 'q'),
      failsWith(stringsFor('fr').onDeviceTooHot),
    );
    expect(phone.runtime.events, isEmpty, reason: 'nothing was loaded or run');
  });
}
