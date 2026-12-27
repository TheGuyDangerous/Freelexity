import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/on_device_phone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a rest without a true sentence leaves the answer as it was', () async {
    SharedPreferences.setMockInitialValues({});
    final phone = await OnDevicePhone.create();
    addTearDown(phone.delete);
    phone.runtime.reply = 'It was built in 1955.';
    final summarizer = Summarizer(createProvider: (_) async => phone.provider);
    Future<String> ask(String cutOff) => summarizer.summarize(
      content: '[1] a (b): text',
      query: 'q',
      cutOffAnswer: cutOff,
    );

    expect(await ask(''), L10n.current.answerNotFound);
    expect(await ask('Bees dance. …'), 'Bees dance.');
  });
}
