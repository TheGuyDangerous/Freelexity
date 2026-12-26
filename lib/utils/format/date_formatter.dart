import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';

String formatTimestamp(
  String timestamp,
  AppLocalizations strings, {
  DateTime? now,
}) {
  final date = DateTime.parse(timestamp);
  final today = now ?? DateTime.now();
  final locale = strings.localeName;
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
