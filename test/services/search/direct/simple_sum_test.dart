import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/direct/simple_sum.dart';

void main() {
  const sums = {
    '12*7': '12 × 7 = 84',
    'what is 12 + 7?': '12 + 7 = 19',
    '¿Cuánto es 0.1+0.2?': '0.1 + 0.2 = 0.3',
    'combien font 9 / 4': '9 ÷ 4 = 2.25',
    '15 - 20 =': '15 - 20 = -5',
    '12 + 7 कितना होता है?': '12 + 7 = 19',
    '999999999 x 999999999': '999999999 × 999999999 = 999999998000000001',
  };
  sums.forEach((question, answer) {
    test(question, () => expect(solveSum(question), answer));
  });

  for (final question in [
    '9/11',
    '24/7',
    '1920x1080',
    '2020-2024',
    '5 / 0',
    '12 + 7 + 3',
    'what is 12',
    '+91 98765',
    '1.000 + 2',
  ]) {
    test('"$question" is searched', () => expect(solveSum(question), isNull));
  }
}
