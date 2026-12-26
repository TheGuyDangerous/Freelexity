import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

ProcessResult bash(
  String script,
  String directory, [
  Map<String, String> environment = const {},
]) => Process.runSync(
  'bash',
  ['-e', '-c', script],
  workingDirectory: directory,
  environment: {
    'GIT_CONFIG_GLOBAL': '/dev/null',
    'GIT_CONFIG_NOSYSTEM': '1',
    'GIT_AUTHOR_NAME': 'Test',
    'GIT_AUTHOR_EMAIL': 'test@example.com',
    'GIT_COMMITTER_NAME': 'Test',
    'GIT_COMMITTER_EMAIL': 'test@example.com',
    'GITHUB_REF': 'refs/heads/main',
    ...environment,
  },
);

String run(
  String script,
  String directory, [
  Map<String, String> environment = const {},
]) {
  final result = bash(script, directory, environment);
  expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  return '${result.stdout}'.trim();
}
