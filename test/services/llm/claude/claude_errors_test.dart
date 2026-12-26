import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_exception.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/llm/fake_claude.dart';

void main() {
  late FakeClaude claude;

  setUp(() {
    claude = FakeClaude();
    saveClaudeKey();
  });

  Future<ClaudeProblem> problem() async {
    try {
      await claude.api.ask(model: 'claude-opus-5-5', content: 'Hi');
    } on ClaudeException catch (e) {
      return e.problem;
    }
    fail('Claude answered');
  }

  final replies = {
    (401, claudeError('authentication_error')): ClaudeProblem.wrongKey,
    (402, claudeError('billing_error')): ClaudeProblem.noCredit,
    (429, claudeError('rate_limit_error', 'enforced_spend_limit_reached')):
        ClaudeProblem.noCredit,
    (429, claudeError('rate_limit_error')): ClaudeProblem.rateLimited,
    (529, claudeError('overloaded_error')): ClaudeProblem.busy,
    (500, 'not an error object'): ClaudeProblem.busy,
    (504, claudeError('timeout_error')): ClaudeProblem.timeout,
    (404, claudeError('not_found_error')): ClaudeProblem.modelMissing,
    (413, 'too large'): ClaudeProblem.tooLarge,
    (400, claudeError('invalid_request_error')): ClaudeProblem.failed,
  };
  for (final MapEntry(key: (status, body), value: expected)
      in replies.entries) {
    test('$status becomes ${expected.name}', () async {
      claude
        ..status = status
        ..body = body;

      expect(await problem(), expected);
    });
  }

  final failures = {
    const SocketException('off'): ClaudeProblem.offline,
    http.ClientException('off'): ClaudeProblem.offline,
    TimeoutException('slow'): ClaudeProblem.timeout,
  };
  for (final MapEntry(key: failure, value: expected) in failures.entries) {
    test('${failure.runtimeType} becomes ${expected.name}', () async {
      claude.failure = failure;

      expect(await problem(), expected);
    });
  }

  test('without a key nothing is sent', () async {
    forgetClaudeKey();

    expect(await problem(), ClaudeProblem.noKey);
    expect(claude.requests, isEmpty);
  });
}
