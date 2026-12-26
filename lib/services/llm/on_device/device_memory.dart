import 'dart:io';

class MemoryInfo {
  const MemoryInfo({required this.totalBytes, required this.availableBytes});

  final int totalBytes;

  final int availableBytes;
}

class DeviceMemory {
  DeviceMemory({Future<String?> Function()? readMeminfo})
    : _readMeminfo = readMeminfo ?? _readProcMeminfo;

  final Future<String?> Function() _readMeminfo;

  Future<MemoryInfo?> read() async {
    final text = await _readMeminfo();
    return text == null ? null : parse(text);
  }

  static MemoryInfo? parse(String text) {
    int? field(String name) {
      final match = RegExp(
        '^$name:\\s+(\\d+)\\s*kB',
        multiLine: true,
      ).firstMatch(text);
      return match == null ? null : int.parse(match.group(1)!) * 1024;
    }

    final total = field('MemTotal');
    final available = field('MemAvailable') ?? field('MemFree');
    if (total == null || available == null) return null;
    return MemoryInfo(totalBytes: total, availableBytes: available);
  }

  static Future<String?> _readProcMeminfo() async {
    if (!Platform.isAndroid && !Platform.isLinux) return null;
    try {
      return await File('/proc/meminfo').readAsString();
    } on FileSystemException {
      return null;
    }
  }
}
