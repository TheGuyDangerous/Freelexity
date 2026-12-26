import '../../../services/llm/on_device/device_memory.dart';

enum RamFit { unknown, fits, tight, tooLarge }

RamFit ramFitOf(int ramBytes, MemoryInfo? memory) {
  if (memory == null) return RamFit.unknown;
  if (ramBytes > memory.totalBytes * 0.8) return RamFit.tooLarge;
  if (ramBytes > memory.availableBytes) return RamFit.tight;
  return RamFit.fits;
}
