import 'dart:io';

import 'package:freelexity/services/llm/on_device/device_conditions.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:freelexity/services/llm/on_device/on_device_provider.dart';
import 'package:path/path.dart' as p;

import 'fake_local_llm_runtime.dart';

class OnDevicePhone {
  final Directory dir;
  final FakeLocalLlmRuntime runtime = FakeLocalLlmRuntime();

  late final OnDeviceModelHost host = OnDeviceModelHost(
    createRuntime: () => runtime,
  );

  OnDevicePhone(this.dir);

  static Future<OnDevicePhone> create() async {
    final phone = OnDevicePhone(
      await Directory.systemTemp.createTemp('on_device_provider_test'),
    );
    await File(phone.modelPath).writeAsBytes([0x47, 0x47, 0x55, 0x46]);
    return phone;
  }

  String get modelPath => p.join(dir.path, 'Llama-3.2-1B-Instruct-Q4_K_M.gguf');

  OnDeviceProvider get provider =>
      OnDeviceProvider(modelPath: modelPath, host: host);

  OnDeviceProvider providerIn(DeviceConditions now) => OnDeviceProvider(
    modelPath: modelPath,
    host: host,
    conditions: FakeConditions(now),
  );

  Future<void> delete() => dir.delete(recursive: true);
}

class FakeConditions extends DeviceConditionsReader {
  final DeviceConditions now;

  FakeConditions(this.now);

  @override
  Future<DeviceConditions> read() async => now;
}
