import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/date_formatter.dart';

void main() {
  final now = DateTime(2024, 12, 10, 18, 30);

  group('formatTimestamp', () {
    test('shows the time for something earlier today', () {
      // intl puts a narrow no-break space (U+202F) before AM/PM.
      final text = formatTimestamp(DateTime(2024, 12, 10, 9, 5).toIso8601String(), now: now);
      expect(text.replaceAll('\u202F', ' '), '9:05 AM');
    });

    test('says Yesterday for one day ago', () {
      expect(formatTimestamp(DateTime(2024, 12, 9, 12).toIso8601String(), now: now), 'Yesterday');
    });

    test('shows the weekday within the last week', () {
      // 6 Dec 2024 was a Friday.
      expect(formatTimestamp(DateTime(2024, 12, 6, 12).toIso8601String(), now: now), 'Fri');
    });

    test('shows the date for anything older', () {
      expect(formatTimestamp(DateTime(2024, 11, 1, 12).toIso8601String(), now: now), 'Nov 1, 2024');
    });

    test('rejects a timestamp that is not ISO 8601', () {
      expect(() => formatTimestamp('not a date', now: now), throwsFormatException);
    });
  });
}
