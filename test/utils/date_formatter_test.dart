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

    test('says Yesterday for late last night, even under 24 hours ago', () {
      // 19.5 hours before `now`, but on the previous calendar day.
      expect(formatTimestamp(DateTime(2024, 12, 9, 23).toIso8601String(), now: now), 'Yesterday');
    });

    test('shows the weekday for two days ago, even under 48 hours ago', () {
      final morning = DateTime(2024, 12, 10, 8);
      // 36 hours earlier, on Sunday 8 Dec.
      expect(formatTimestamp(DateTime(2024, 12, 8, 20).toIso8601String(), now: morning), 'Sun');
    });

    test('shows the date for the same weekday a week ago', () {
      final morning = DateTime(2024, 12, 10, 8);
      // Under seven days earlier, but seven calendar days: "Tue" would be ambiguous.
      expect(formatTimestamp(DateTime(2024, 12, 3, 23).toIso8601String(), now: morning), 'Dec 3, 2024');
    });

    test('counts calendar days across a change of month', () {
      final newYear = DateTime(2025, 1, 1, 0, 30);
      expect(formatTimestamp(DateTime(2024, 12, 31, 23, 45).toIso8601String(), now: newYear), 'Yesterday');
    });

    test('rejects a timestamp that is not ISO 8601', () {
      expect(() => formatTimestamp('not a date', now: now), throwsFormatException);
    });
  });
}
