import 'package:flutter_test/flutter_test.dart';

import '../helpers/platform/git_shell.dart';
import '../helpers/platform/release_repository.dart';
import '../helpers/platform/workflow_step.dart';

void main() {
  late ReleaseRepository repository;

  setUp(() => repository = ReleaseRepository());

  tearDown(() => repository.deleteFiles());

  test('a release takes the next patch version and the run number', () {
    final commit = repository.merge('a');

    final next = repository.version(commit, runNumber: 7);
    expect(next, {'name': '0.9.10', 'number': '7', 'label': '0.9.10'});

    repository.publish(next, commit);
    expect(repository.versionOnMain(), '0.9.10+7');
  });

  test('a merge during a release still gets a version of its own', () {
    final first = repository.merge('a');
    final firstVersion = repository.version(first, runNumber: 7);
    final second = repository.merge('b');
    repository.publish(firstVersion, first);

    final secondVersion = repository.version(second, runNumber: 8);
    expect(secondVersion['name'], '0.9.11');

    repository.publish(secondVersion, second);
    expect(repository.versionOnMain(), '0.9.11+8');
  });

  test('publishing again after a failed upload does not need a new bump', () {
    final commit = repository.merge('a');
    final next = repository.version(commit, runNumber: 7);
    repository.publish(next, commit, tag: false);

    repository.publish(next, commit);

    expect(repository.versionOnMain(), '0.9.10+7');
  });

  test('an old run cannot replace the release of a newer one', () {
    final check =
        workflowStep('publish', 'no other run released')['run'] as String;
    final commit = repository.merge('a');
    final old = repository.version(commit, runNumber: 7);
    final newer = repository.version(commit, runNumber: 8);
    expect(newer['name'], old['name']);
    run(
      check,
      repository.checkout('main'),
      repository.publishEnvironment(newer),
    );
    repository.publish(newer, commit);

    final refused = bash(
      check,
      repository.checkout('main'),
      repository.publishEnvironment(old),
    );
    expect(refused.exitCode, 1);
    expect(refused.stdout, contains('already released 0.9.10'));
    run(
      check,
      repository.checkout('main'),
      repository.publishEnvironment(newer),
    );
  });
}
