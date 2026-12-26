import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

void main() {
  final ci =
      loadYaml(File('.github/workflows/ci.yml').readAsStringSync()) as YamlMap;
  final job = (ci['jobs'] as YamlMap)['test'] as YamlMap;

  /// What each step of the analyze and test job runs, in order.
  final commands = (job['steps'] as YamlList)
      .cast<YamlMap>()
      .map((step) => '${step['run'] ?? ''}'.trim())
      .toList();

  test('pull requests fail when a file is not formatted', () {
    expect(
      commands,
      contains('dart format --output=none --set-exit-if-changed .'),
    );
  });

  test('the formatting is checked after pub get and before analyzing', () {
    final pubGet = commands.indexOf('flutter pub get');
    final format = commands.indexWhere((run) => run.startsWith('dart format'));
    final analyze = commands.indexWhere(
      (run) => run.startsWith('flutter analyze'),
    );

    expect(pubGet, isNonNegative);
    expect(format, greaterThan(pubGet));
    expect(analyze, greaterThan(format));
  });

  test('pull requests fail on any analyzer issue, infos and lints too', () {
    final analyze = commands.singleWhere(
      (run) => run.startsWith('flutter analyze'),
    );

    // The rules added in analysis_options.yaml are info-level lints.
    expect(analyze, contains('--fatal-infos'));
    expect(analyze, contains('--fatal-warnings'));
    expect(analyze, isNot(contains('--no-fatal')));
  });

  test(
    'the iOS build is only skipped where the release workflow builds the IPA',
    () {
      final release = loadYaml(
        File('.github/workflows/build_and_release.yml').readAsStringSync(),
      ) as YamlMap;
      final ciJob = (ci['jobs'] as YamlMap)['build-ios'] as YamlMap;
      final releaseJob = (release['jobs'] as YamlMap)['build-ios'] as YamlMap;
      List<Object?> pushed(YamlMap workflow) => [
        ...((workflow['on'] as YamlMap)['push'] as YamlMap)['branches']
            as YamlList,
      ];

      expect(ciJob['if'], "github.event_name != 'push'");
      expect(pushed(release), containsAll(pushed(ci)));
      expect(releaseJob['if'], isNull);
    },
  );
}
