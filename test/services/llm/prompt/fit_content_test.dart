import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/fit_content.dart';

void main() {
  test('keeps whole sources, the best ones first', () {
    final content = [for (var i = 1; i <= 9; i++) '[$i] ${'word ' * 20}'];

    final fitted = fitContent(content.join('\n'), 100);

    expect(fitted, content.take(3).join('\n'));
  });

  test('counts Hindi letters as more', () {
    expect(roughTokens('शहद'), greaterThan(roughTokens('bee') * 2));
  });
}
