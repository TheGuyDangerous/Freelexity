import '../../l10n/l10n.dart';
import 'number_formatter.dart';

String formatBytes(int bytes, AppLocalizations strings) {
  if (bytes < 1000) {
    return strings.byteSize(formatNumber(bytes, strings), 'b');
  }
  const units = ['kb', 'mb', 'gb', 'tb'];
  var value = bytes / 1000;
  var unit = 0;
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  final digits = value >= 100 ? 0 : (value >= 10 ? 1 : 2);
  return strings.byteSize(
    formatNumber(value, strings, decimalDigits: digits),
    units[unit],
  );
}
