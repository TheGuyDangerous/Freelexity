import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/user_agent_rotator.dart';

import '../../../helpers/google/fake_google.dart';

void main() {
  test('rejects an empty list', () {
    expect(() => UserAgentRotator(userAgents: const []), throwsArgumentError);
  });

  test('a single agent is reused', () {
    final rotator = UserAgentRotator(userAgents: const ['only']);
    expect([rotator.next(), rotator.next()], ['only', 'only']);
  });

  test('follows the random source', () {
    final rotator = UserAgentRotator(
      userAgents: const ['a', 'b', 'c'],
      random: SequenceRandom([2, 1, 1]),
    );
    expect([rotator.next(), rotator.next(), rotator.next()], ['c', 'b', 'c']);
  });
}
