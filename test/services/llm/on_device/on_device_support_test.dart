import 'dart:ffi';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/on_device_support.dart';

void main() {
  test('runs models on the CPUs llamadart ships llama.cpp for', () {
    expect(onDeviceInferenceSupported(Abi.androidArm64), isTrue);
    expect(onDeviceInferenceSupported(Abi.androidX64), isTrue);
    expect(onDeviceInferenceSupported(Abi.iosArm64), isTrue);
    expect(onDeviceInferenceSupported(Abi.macosArm64), isTrue);
  });

  test('not on 32-bit Android, whose APK has no llama.cpp', () {
    expect(onDeviceInferenceSupported(Abi.androidArm), isFalse);
    expect(onDeviceInferenceSupported(Abi.androidIA32), isFalse);
  });
}
