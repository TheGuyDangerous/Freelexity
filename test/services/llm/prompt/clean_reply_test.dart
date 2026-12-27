import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/clean_reply.dart';

void main() {
  test('removes what the model thought, also while it still thinks', () {
    expect(cleanReply('<think>step 1\nstep 2</think>\n  Answer. '), 'Answer.');
    expect(cleanReply('<think>step 1'), '');
    expect(cleanReply('Plain answer.'), 'Plain answer.');
  });
}
