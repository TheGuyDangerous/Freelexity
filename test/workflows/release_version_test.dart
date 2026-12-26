import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// Runs the version steps of build_and_release.yml, exactly as the workflow has
/// them, on a throwaway repository.
void main() {
  final jobs = (loadYaml(
          File('.github/workflows/build_and_release.yml').readAsStringSync())
      as YamlMap)['jobs'] as YamlMap;

  /// The step of [job] whose name contains [name].
  YamlMap step(String job, String name) =>
      ((jobs[job] as YamlMap)['steps'] as YamlList)
          .cast<YamlMap>()
          .singleWhere((step) => '${step['name']}'.contains(name));

  late Directory temp;
  late String origin;

  ProcessResult bash(String script, String directory,
          [Map<String, String> environment = const {}]) =>
      Process.runSync(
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

  String run(String script, String directory,
      [Map<String, String> environment = const {}]) {
    final result = bash(script, directory, environment);
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
    return '${result.stdout}'.trim();
  }

  /// A fresh clone, like actions/checkout makes for every job.
  String checkout(String ref) {
    final clone = Directory(temp.path).createTempSync('clone').path;
    run('git clone -q "$origin" . && git checkout -q "$ref"', clone);
    return clone;
  }

  /// Merges a change into main and returns its commit.
  String merge(String file) => run(
        'touch $file && git add . && git commit -qm "Add $file" && '
        'git push -q origin HEAD:main && git rev-parse HEAD',
        checkout('main'),
      );

  /// The outputs of the version job for a push of [commit].
  Map<String, String> version(String commit, {required int runNumber}) {
    final outputs = File('${temp.path}/outputs')..writeAsStringSync('');
    run(step('version', 'Next version')['run'] as String, checkout(commit),
        {'GITHUB_OUTPUT': outputs.path, 'GITHUB_RUN_NUMBER': '$runNumber'});
    return {
      for (final line in outputs.readAsLinesSync())
        line.split('=').first: line.split('=').last,
    };
  }

  Map<String, String> publishEnvironment(Map<String, String> version) => {
        'VERSION_NAME': version['name']!,
        'VERSION_NUMBER': version['number']!,
        'GITHUB_OUTPUT': '${temp.path}/outputs',
      };

  /// Pushes the bump for [version], built from [commit], and tags it like the
  /// release action does.
  void publish(Map<String, String> version, String commit, {bool tag = true}) {
    final checkoutStep =
        ((jobs['publish'] as YamlMap)['steps'] as YamlList).first as YamlMap;
    final ref = (checkoutStep['with'] as YamlMap)['ref'];
    final clone = checkout(ref as String? ?? commit);
    final outputs = File('${temp.path}/outputs')..writeAsStringSync('');
    run(step('publish', 'version bump')['run'] as String, clone,
        publishEnvironment(version));
    final sha = outputs.readAsStringSync().trim().split('sha=').last;
    if (tag) {
      run('git tag v${version['name']} $sha && git push -q origin --tags',
          clone);
    }
  }

  String versionOnMain() =>
      run("sed -n 's/^version: //p' pubspec.yaml", checkout('main'));

  setUp(() {
    temp = Directory.systemTemp.createTempSync('release_version_test');
    origin = '${temp.path}/origin.git';
    run('git init -q --bare -b main "$origin"', temp.path);
    final clone = Directory(temp.path).createTempSync('seed').path;
    run(
      'git init -q -b main && printf "name: app\\nversion: 0.9.8+1\\n" > pubspec.yaml && '
      'git add . && git commit -qm Start && '
      // The repository has tags like these from its first releases.
      'git tag v0.28 && git tag v.v.1 && '
      'printf "name: app\\nversion: 0.9.9+2\\n" > pubspec.yaml && '
      'git commit -qam Bump && git tag v0.9.9 && '
      'git push -q "$origin" main --tags',
      clone,
    );
  });

  tearDown(() => temp.deleteSync(recursive: true));

  test('a release takes the next patch version and the run number', () {
    final commit = merge('a');

    final next = version(commit, runNumber: 7);
    expect(next, {'name': '0.9.10', 'number': '7', 'label': '0.9.10'});

    publish(next, commit);
    expect(versionOnMain(), '0.9.10+7');
  });

  // The iOS build makes this likely: the second push waits for the first
  // release, whose tag is then on a commit after the second push.
  test('a merge during a release still gets a version of its own', () {
    final first = merge('a');
    final firstVersion = version(first, runNumber: 7);
    final second = merge('b');
    publish(firstVersion, first);

    final secondVersion = version(second, runNumber: 8);
    expect(secondVersion['name'], '0.9.11');

    publish(secondVersion, second);
    expect(versionOnMain(), '0.9.11+8');
  });

  test('publishing again after a failed upload does not need a new bump', () {
    final commit = merge('a');
    final next = version(commit, runNumber: 7);
    publish(next, commit, tag: false);

    publish(next, commit);

    expect(versionOnMain(), '0.9.10+7');
  });

  test('an old run cannot replace the release of a newer one', () {
    final check = step('publish', 'no other run released')['run'] as String;
    final commit = merge('a');
    // The first run failed, so the second one took the same version.
    final old = version(commit, runNumber: 7);
    final newer = version(commit, runNumber: 8);
    expect(newer['name'], old['name']);
    run(check, checkout('main'), publishEnvironment(newer));
    publish(newer, commit);

    final refused = bash(check, checkout('main'), publishEnvironment(old));
    expect(refused.exitCode, 1);
    expect(refused.stdout, contains('already released 0.9.10'));
    // Repeating the run that made the release is fine.
    run(check, checkout('main'), publishEnvironment(newer));
  });
}
