import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/device_conditions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(DeviceConditionsReader.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('reads the temperature and the battery saver', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'conditions');
      return {'thermal': 2, 'batterySaver': true};
    });

    final now = await DeviceConditionsReader().read();

    expect(now.thermal, ThermalStatus.moderate);
    expect(now.batterySaver, isTrue);
    expect(now.shouldSave, isTrue);
    expect(now.tooHot, isFalse);
  });

  test('knows nothing without the phone, and sets no limits', () async {
    final now = await DeviceConditionsReader().read();

    expect(now, same(DeviceConditions.unknown));
    expect(now.shouldSave, isFalse);
    expect(now.tooHot, isFalse);
  });

  test('ignores odd values', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => {'thermal': 99});

    final now = await DeviceConditionsReader().read();

    expect(now.thermal, ThermalStatus.none);
    expect(now.shouldSave, isFalse);
  });

  test('the iPhone answers on the same channel', () {
    final delegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();

    expect(delegate, contains('"${DeviceConditionsReader.channelName}"'));
    expect(delegate, contains('"conditions"'));
    expect(delegate, contains('isLowPowerModeEnabled'));
    expect(delegate, contains('thermalState'));
  });

  test('both activities answer on the same channel', () {
    const kotlin = 'android/app/src/main/kotlin/com/sannidhya/freelexity';
    final channelSource = File('$kotlin/DeviceConditionsChannel.kt')
        .readAsStringSync();

    expect(
      channelSource,
      contains('const val NAME = "${DeviceConditionsReader.channelName}"'),
    );
    expect(channelSource, contains('currentThermalStatus'));
    expect(channelSource, contains('isPowerSaveMode'));
    for (final activity in ['MainActivity.kt', 'AssistantActivity.kt']) {
      expect(
        File('$kotlin/$activity').readAsStringSync(),
        contains('DeviceConditionsChannel.register(flutterEngine, this)'),
        reason: activity,
      );
    }
  });
}
