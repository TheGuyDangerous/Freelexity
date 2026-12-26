import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/date_formatter.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/l10n.dart';

void main() {
  // The app loads this data with its localization delegates.
  setUpAll(initializeDateFormatting);

  final now = DateTime(2024, 12, 10, 18, 30);
  final en = stringsFor('en');

  String format(DateTime date, {String language = 'en', DateTime? at}) =>
      formatTimestamp(
        date.toIso8601String(),
        stringsFor(language),
        now: at ?? now,
      )
      // intl puts a narrow no-break space (U+202F) before AM/PM.
      .replaceAll('\u202F', ' ');

  group('formatTimestamp', () {
    test('shows the time for something earlier today', () {
      expect(format(DateTime(2024, 12, 10, 9, 5)), '9:05 AM');
    });

    test('says Yesterday for one day ago', () {
      expect(format(DateTime(2024, 12, 9, 12)), 'Yesterday');
    });

    test('shows the weekday within the last week', () {
      // 6 Dec 2024 was a Friday.
      expect(format(DateTime(2024, 12, 6, 12)), 'Fri');
    });

    test('shows the date for anything older', () {
      expect(format(DateTime(2024, 11, 1, 12)), 'Nov 1, 2024');
    });

    test('says Yesterday for late last night, even under 24 hours ago', () {
      // 19.5 hours before `now`, but on the previous calendar day.
      expect(format(DateTime(2024, 12, 9, 23)), 'Yesterday');
    });

    test('shows the weekday for two days ago, even under 48 hours ago', () {
      final morning = DateTime(2024, 12, 10, 8);
      // 36 hours earlier, on Sunday 8 Dec.
      expect(format(DateTime(2024, 12, 8, 20), at: morning), 'Sun');
    });

    test('shows the date for the same weekday a week ago', () {
      final morning = DateTime(2024, 12, 10, 8);
      // Under seven days earlier, but seven calendar days: "Tue" would be ambiguous.
      expect(format(DateTime(2024, 12, 3, 23), at: morning), 'Dec 3, 2024');
    });

    test('counts calendar days across a change of month', () {
      final newYear = DateTime(2025, 1, 1, 0, 30);
      expect(format(DateTime(2024, 12, 31, 23, 45), at: newYear), 'Yesterday');
    });

    test('rejects a timestamp that is not ISO 8601', () {
      expect(
        () => formatTimestamp('not a date', en, now: now),
        throwsFormatException,
      );
    });
  });

  group('formatTimestamp in other languages', () {
    final evening = DateTime(2024, 12, 10, 21, 5);

    test('writes Spanish times, days and dates', () {
      expect(format(evening, language: 'es'), '21:05');
      expect(format(DateTime(2024, 12, 9, 12), language: 'es'), 'Ayer');
      expect(format(DateTime(2024, 12, 6, 12), language: 'es'), 'vie');
      expect(format(DateTime(2024, 11, 1, 12), language: 'es'), '1 nov 2024');
    });

    test('writes French times, days and dates', () {
      expect(format(evening, language: 'fr'), '21:05');
      expect(format(DateTime(2024, 12, 9, 12), language: 'fr'), 'Hier');
      expect(format(DateTime(2024, 12, 6, 12), language: 'fr'), 'ven.');
      expect(format(DateTime(2024, 11, 1, 12), language: 'fr'), '1 nov. 2024');
    });

    test('writes Hindi times, days and dates', () {
      expect(format(evening, language: 'hi'), '9:05 pm');
      expect(format(DateTime(2024, 12, 9, 12), language: 'hi'), 'कल');
      expect(format(DateTime(2024, 12, 6, 12), language: 'hi'), 'शुक्र');
      expect(format(DateTime(2024, 11, 1, 12), language: 'hi'), '1 नव॰ 2024');
    });
  });
}
