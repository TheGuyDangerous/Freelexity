import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/number_formatter.dart';

import '../helpers/l10n.dart';

void main() {
  group('formatPercent', () {
    test('writes the percent sign the way each language does', () {
      expect(formatPercent(0.45, stringsFor('en')), '45%');
      expect(formatPercent(0.45, stringsFor('hi')), '45%');
      // Spanish and French put a no-break space before the sign.
      expect(formatPercent(0.45, stringsFor('es')), '45\u00A0%');
      expect(formatPercent(0.45, stringsFor('fr')), '45\u00A0%');
    });

    test('rounds to whole percent', () {
      expect(formatPercent(0, stringsFor('en')), '0%');
      expect(formatPercent(0.996, stringsFor('en')), '100%');
      expect(formatPercent(0.123, stringsFor('en')), '12%');
    });
  });

  group('formatNumber', () {
    test('groups thousands the way each language does', () {
      expect(formatNumber(1234567, stringsFor('en')), '1,234,567');
      expect(formatNumber(1234567, stringsFor('es')), '1.234.567');
      expect(formatNumber(1234567, stringsFor('fr')), '1\u202F234\u202F567');
      // Indian grouping: lakhs and crores.
      expect(formatNumber(1234567, stringsFor('hi')), '12,34,567');
    });

    test('writes decimals with the language separator', () {
      expect(formatNumber(0.6, stringsFor('en'), decimalDigits: 1), '0.6');
      expect(formatNumber(0.6, stringsFor('es'), decimalDigits: 1), '0,6');
      expect(formatNumber(0.6, stringsFor('fr'), decimalDigits: 1), '0,6');
      expect(formatNumber(0.6, stringsFor('hi'), decimalDigits: 1), '0.6');
    });
  });
}
