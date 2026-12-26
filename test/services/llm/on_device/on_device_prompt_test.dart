import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/on_device_prompt.dart';

import '../../../helpers/l10n/l10n.dart';

void main() {
  test('cuts long sources so that the prompt is read quickly', () {
    expect(
      onDevicePrompt(query: 'q', content: '${'x' * 500}\nshort'),
      '${'x' * 300}\nshort\nQuestion: q',
    );
  });

  test('asks for the language of the app', () {
    useLocale('hi');
    expect(onDeviceSystemPrompt(), endsWith('Write your answer in Hindi.'));
  });
}
