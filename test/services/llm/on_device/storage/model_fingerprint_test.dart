import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/storage/model_fingerprint.dart';

import '../../../../helpers/llm/on_device_phone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OnDevicePhone phone;

  setUp(() async => phone = await OnDevicePhone.create());

  tearDown(() => phone.delete());

  test(
    'a different file under the same name gets another fingerprint',
    () async {
      final first = await modelFingerprint(phone.modelPath);

      await File(phone.modelPath).writeAsBytes(List.filled(64, 0x47));
      await File(phone.modelPath)
          .setLastModified(DateTime.now().add(const Duration(minutes: 1)));
      final second = await modelFingerprint(phone.modelPath);

      expect(first, isNotNull);
      expect(second, isNot(first));
      expect(await modelFingerprint('${phone.dir.path}/missing.gguf'), isNull);
    },
  );
}
