import 'package:intl/intl.dart';

/// Formats a history timestamp: a time for today, "Yesterday", a weekday within
/// the last week, otherwise a date. [now] is for tests; it defaults to the clock.
String formatTimestamp(String timestamp, {DateTime? now}) {
  final date = DateTime.parse(timestamp);
  final difference = (now ?? DateTime.now()).difference(date);

  if (difference.inDays == 0) {
    return DateFormat.jm().format(date);
  } else if (difference.inDays == 1) {
    return 'Yesterday';
  } else if (difference.inDays < 7) {
    return DateFormat.E().format(date);
  } else {
    return DateFormat.yMMMd().format(date);
  }
}
