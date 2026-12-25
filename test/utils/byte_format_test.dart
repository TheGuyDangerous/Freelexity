import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/byte_format.dart';

void main() {
  test('formats bytes with decimal units', () {
    expect(formatBytes(0), '0 B');
    expect(formatBytes(999), '999 B');
    expect(formatBytes(1500), '1.50 KB');
    expect(formatBytes(491400032), '491 MB');
    expect(formatBytes(807694464), '808 MB');
    expect(formatBytes(2393232672), '2.39 GB');
    expect(formatBytes(12 * 1000 * 1000 * 1000), '12.0 GB');
  });
}
