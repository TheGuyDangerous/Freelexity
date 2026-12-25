import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// [fraction] (0 to 1) as a whole percentage the way [strings]' language
/// writes it: "45%" in English, "45 %" in French.
String formatPercent(double fraction, AppLocalizations strings) =>
    NumberFormat.percentPattern(strings.localeName).format(fraction);

/// [value] with [decimalDigits] decimals and the language's separators:
/// "1,234" in English, "1.234" in Spanish, "0,6" in French.
String formatNumber(num value, AppLocalizations strings,
        {int decimalDigits = 0}) =>
    NumberFormat.decimalPatternDigits(
            locale: strings.localeName, decimalDigits: decimalDigits)
        .format(value);
