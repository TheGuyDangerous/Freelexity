import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';

String formatPercent(double fraction, AppLocalizations strings) =>
    NumberFormat.percentPattern(strings.localeName).format(fraction);

String formatNumber(
  num value,
  AppLocalizations strings, {
  int decimalDigits = 0,
}) => NumberFormat.decimalPatternDigits(
  locale: strings.localeName,
  decimalDigits: decimalDigits,
).format(value);
