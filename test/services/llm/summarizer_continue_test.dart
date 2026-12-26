import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/continuing_provider.dart';

void main() {
  test('writes on from the last sentence and remembers the whole', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ContinuingProvider();
    final summarizer = Summarizer(createProvider: (_) async => provider);
    final drafts = <String>[];
    Future<String> ask({String cutOffAnswer = ''}) => summarizer.summarize(
      content: 'c',
      query: 'q',
      cutOffAnswer: cutOffAnswer,
      onText: drafts.add,
    );

    expect(await ask(), 'One. …');
    expect(await ask(cutOffAnswer: 'One. …'), 'One. Two.');
    expect(provider.written, ['', 'One.']);
    expect(drafts, ['One.', 'One. Two.']);
    expect(await ask(), 'One. Two.', reason: 'from the cache');
  });
}
