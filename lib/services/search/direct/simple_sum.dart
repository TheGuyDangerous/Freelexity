const String _number = r'(\d{1,9}(?:\.\d{1,6})?)';

final RegExp _questionWords = RegExp(
  "^(what is|what's|how much is|cuánto es|cuanto es|combien font|combien fait)"
  r'\s+|\s*(कितना|कितने) (होता है|होते हैं)|[?¿\s]+$|^¿',
  caseSensitive: false,
);
final RegExp _clearSum = RegExp('^$_number\\s*([+*×÷])\\s*$_number\\s*=?\$');
final RegExp _spacedSum = RegExp('^$_number\\s+([-/x])\\s+$_number\\s*=?\$');

String? solveSum(String question) {
  final text = question.trim().replaceAll(_questionWords, '');
  final sum = _clearSum.firstMatch(text) ?? _spacedSum.firstMatch(text);
  if (sum == null) return null;

  final a = num.parse(sum[1]!);
  final b = num.parse(sum[3]!);
  final sign = sum[2]!.replaceAll(RegExp('[*x]'), '×').replaceAll('/', '÷');
  if (sign == '÷' && b == 0) return null;
  final result = switch (sign) {
    '+' => a + b,
    '-' => a - b,
    '×' => a * b,
    _ => a / b,
  };
  return '${sum[1]} $sign ${sum[3]} = ${_plain(result)}';
}

String _plain(num value) {
  if (value == value.roundToDouble()) return '${value.round()}';
  return '${double.parse(value.toStringAsPrecision(12))}';
}
