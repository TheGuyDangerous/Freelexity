import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/fake_claude.dart';

void main() {
  late FakeClaude claude;

  setUp(() {
    claude = FakeClaude();
    saveClaudeKey();
  });

  Future<void> ask() => claude.api.ask(model: 'claude-opus-5-5', content: 'Hi');

  test('a refusal throws away what was already written', () async {
    claude.events = claudeEvents(['Half an ans'], stopReason: 'refusal');

    await expectLater(ask(), failsWith(startsWith('Claude declined')));
  });

  test('an error in the middle of the answer is reported', () async {
    claude.events = [
      ...claudeEvents(['Half'], stopReason: null),
      claudeError('overloaded_error'),
    ];

    await expectLater(ask(), failsWith(startsWith('Claude is very busy')));
  });

  test('an answer that just ends means the connection was lost', () async {
    claude.events = claudeEvents(['Half'], stopReason: null);

    await expectLater(ask(), failsWith(startsWith('Could not reach Claude')));
  });

  test('an empty answer is an error', () async {
    claude.events = claudeEvents([], stopReason: 'max_tokens');

    await expectLater(ask(), failsWith(startsWith('Claude wrote no answer')));
  });

  test('other errors show the reason Anthropic gives', () async {
    claude
      ..status = 400
      ..body = claudeError('invalid_request_error');

    await expectLater(
      ask(),
      failsWith('Claude could not answer: What Anthropic says'),
    );
  });

  test('errors are in the language of the app', () async {
    useLocale('es');
    claude
      ..status = 401
      ..body = claudeError('authentication_error');

    await expectLater(ask(), failsWith(startsWith('Claude no aceptó')));
  });
}
