import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/device_memory.dart';

const _meminfo = '''
MemTotal:        7843560 kB
MemFree:          201548 kB
MemAvailable:    3120044 kB
Buffers:            2456 kB
Cached:          2955212 kB
''';

void main() {
  test('reads total and available RAM from /proc/meminfo', () async {
    final info = await DeviceMemory(readMeminfo: () async => _meminfo).read();

    expect(info, isNotNull);
    expect(info!.totalBytes, 7843560 * 1024);
    expect(info.availableBytes, 3120044 * 1024);
  });

  test('falls back to MemFree on old kernels without MemAvailable', () {
    final info = DeviceMemory.parse('MemTotal: 1000 kB\nMemFree: 400 kB\n');

    expect(info!.availableBytes, 400 * 1024);
  });

  test('reports nothing when the platform has no meminfo', () async {
    expect(await DeviceMemory(readMeminfo: () async => null).read(), isNull);
    expect(DeviceMemory.parse('garbage'), isNull);
  });
}
