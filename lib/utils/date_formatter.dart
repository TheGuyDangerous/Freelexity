import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Formats a history timestamp the way [strings]' language writes it: a time
/// for today, "Yesterday", a weekday within the last week, otherwise a date.
/// [now] is for tests; it defaults to the clock.
String formatTimestamp(
  String timestamp,
  AppLocalizations strings, {
  DateTime? now,
}) {
  final date = DateTime.parse(timestamp);
  final today = now ?? DateTime.now();
  final locale = strings.localeName;
  // Count calendar days, not 24-hour periods: 11 PM last night is
  // "Yesterday" even at 9 AM. UTC dates keep DST changes out of the count.
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;

  if (days == 0) {
    return DateFormat.jm(locale).format(date);
  } else if (days == 1) {
    return strings.historyYesterday;
  } else if (days < 7) {
    return DateFormat.E(locale).format(date);
  } else {
    return DateFormat.yMMMd(locale).format(date);
  }
}
