import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/user_agent_rotator.dart';

import '../../../helpers/google/fake_google.dart';
import '../../../helpers/google/google_fixture.dart';

void main() {
  late FakeGoogle fake;

  setUp(() => fake = FakeGoogle());

  test('spaces consecutive requests at least two seconds apart', () async {
    final google = fake.service((_) async => html(fixture('web_results.html')));

    await google.search('first', maxResults: 1);
    await google.search('second', maxResults: 1);

    expect(fake.sleeps, [const Duration(seconds: 2)]);
  });

  test('rotates user agents and never repeats one back to back', () async {
    final google = fake.service(
      (_) async => html(fixture('web_results.html')),
      random: SequenceRandom([0, 0, 2]),
    );

    for (final query in ['a', 'b', 'c']) {
      await google.search(query, maxResults: 1);
    }

    final agents = fake.requests.map((r) => r.headers['User-Agent']).toList();
    expect(agents, [
      UserAgentRotator.defaultUserAgents[0],
      UserAgentRotator.defaultUserAgents[1],
      UserAgentRotator.defaultUserAgents[2],
    ]);
    expect(fake.requests.first.headers['Accept-Language'], startsWith('en-US'));
  });
}
