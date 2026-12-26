import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

YamlMap readWorkflow(String name) =>
    loadYaml(File('.github/workflows/$name').readAsStringSync()) as YamlMap;

/// Everything the steps of a job run, in order.
String commands(YamlMap job) => (job['steps'] as YamlList)
    .cast<YamlMap>()
    .map((step) => step['run'] ?? '')
    .join('\n');

void main() {
  final release = readWorkflow('build_and_release.yml');
  final jobs = release['jobs'] as YamlMap;
  YamlMap jobNamed(String name) => jobs[name] as YamlMap;
  final publish = jobNamed('publish');

  test('publishes only from main, after both builds', () {
    expect(publish['if'], "github.ref == 'refs/heads/main'");
    expect(
      publish['needs'],
      containsAll(['version', 'build-android', 'build-ios']),
    );
    expect(jobNamed('build-android')['needs'], contains('test'));
    expect(jobNamed('build-ios')['needs'], contains('test'));
  });

  test('only the publish job can push the version bump and the release', () {
    expect(release['permissions'], {'contents': 'read'});
    for (final MapEntry(key: name, value: job as YamlMap) in jobs.entries) {
      final publishes = name == 'publish';
      expect(commands(job).contains('git push'), publishes, reason: '$name');
      expect(job['permissions'] != null, publishes, reason: '$name');
    }
  });

  test('both apps get the version of the version job', () {
    for (final (job, build) in [
      ('build-android', 'flutter build apk'),
      ('build-ios', 'flutter build ios'),
    ]) {
      final env = jobNamed(job)['env'] as YamlMap;
      expect(env['VERSION_NAME'], r'${{ needs.version.outputs.name }}');
      expect(env['VERSION_NUMBER'], r'${{ needs.version.outputs.number }}');
      final command = commands(jobNamed(job))
          .split('\n')
          .singleWhere((line) => line.startsWith(build));
      expect(
        command,
        endsWith(
          r'--build-name "$VERSION_NAME" --build-number "$VERSION_NUMBER"',
        ),
      );
    }
  });

  test('the release holds the APKs and the IPA and says how to install it', () {
    final options =
        (publish['steps'] as YamlList).cast<YamlMap>().singleWhere(
              (step) =>
                  '${step['uses']}'.startsWith('softprops/action-gh-release'),
            )['with']
            as YamlMap;
    expect(options['files'], allOf(contains('*.apk'), contains('*.ipa')));
    expect(options['fail_on_unmatched_files'], isTrue);
    expect(
      options['body'],
      allOf(contains('not signed'), contains('AltStore')),
    );
  });

  test('pull requests build iOS with the toolchain of a release', () {
    final ci = readWorkflow('ci.yml');
    expect(ci['env'], release['env']);
    final ios = (ci['jobs'] as YamlMap)['build-ios'] as YamlMap;
    expect(ios['runs-on'], jobNamed('build-ios')['runs-on']);
    expect(commands(ios), contains('tool/package_ipa.sh'));
  });
}
