import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/device_conditions.dart';
import 'package:freelexity/services/llm/on_device/downloads/download_device.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel(DeviceConditionsReader.channelName);
  const device = DownloadDevice();

  void answer(Object? Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(channel, (call) async => handler(call));
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  test('compares the free storage', () async {
    answer((call) => call.method == 'freeBytes' ? 100 : null);

    expect(await device.hasRoomFor(100), isTrue);
    expect(await device.hasRoomFor(101), isFalse);
  });

  test('knows when Android dropped the downloads', () async {
    answer((call) => call.method == 'hasTransferJobs' ? false : null);
    expect(await device.hasLostDownloads(), isTrue);

    answer((call) => true);
    expect(await device.hasLostDownloads(), isFalse);
  });

  test('does not stand in the way when the phone cannot tell', () async {
    expect(await device.hasRoomFor(1 << 60), isTrue);
    expect(await device.hasLostDownloads(), isFalse);
  });
}
