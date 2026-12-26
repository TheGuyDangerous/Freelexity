import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/format/byte_format.dart';

import '../../helpers/l10n/l10n.dart';

void main() {
  test('formats bytes with decimal units', () {
    final en = stringsFor('en');
    expect(formatBytes(0, en), '0 B');
    expect(formatBytes(999, en), '999 B');
    expect(formatBytes(1500, en), '1.50 KB');
    expect(formatBytes(491400032, en), '491 MB');
    expect(formatBytes(807694464, en), '808 MB');
    expect(formatBytes(2393232672, en), '2.39 GB');
    expect(formatBytes(12 * 1000 * 1000 * 1000, en), '12.0 GB');
  });

  test('uses a decimal comma in Spanish', () {
    final es = stringsFor('es');
    expect(formatBytes(1500, es), '1,50 KB');
    expect(formatBytes(2393232672, es), '2,39 GB');
    expect(formatBytes(491400032, es), '491 MB');
  });

  test('uses octets and a no-break space in French', () {
    final fr = stringsFor('fr');
    expect(formatBytes(999, fr), '999\u00A0o');
    expect(formatBytes(1500, fr), '1,50\u00A0Ko');
    expect(formatBytes(807694464, fr), '808\u00A0Mo');
    expect(formatBytes(2393232672, fr), '2,39\u00A0Go');
  });

  test('uses the usual unit symbols in Hindi', () {
    final hi = stringsFor('hi');
    expect(formatBytes(1500, hi), '1.50 KB');
    expect(formatBytes(2393232672, hi), '2.39 GB');
  });
}
