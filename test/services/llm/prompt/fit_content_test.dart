import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/fit_content.dart';

void main() {
  test('keeps whole sources, the best ones first', () {
    final content = [for (var i = 1; i <= 9; i++) '[$i] ${'word ' * 20}'];

    final fitted = fitContent(content.join('\n'), 100);

    expect(fitted, content.take(3).join('\n'));
  });

  test('cuts a first source that is too long on its own', () {
    final fitted = fitContent('[1] ${'word ' * 200}', 100);

    expect(fitted, startsWith('[1] word word'));
    expect(roughTokens(fitted), inInclusiveRange(95, 100));
  });

  test('counts Hindi letters as more', () {
    expect(roughTokens('शहद'), greaterThan(roughTokens('bee') * 2));
  });
}
