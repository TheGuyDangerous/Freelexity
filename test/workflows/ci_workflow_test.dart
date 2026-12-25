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
    expect(commands,
        contains('dart format --output=none --set-exit-if-changed .'));
  });

  test('the formatting is checked after pub get and before analyzing', () {
    final pubGet = commands.indexOf('flutter pub get');
    final format = commands.indexWhere((run) => run.startsWith('dart format'));
    final analyze =
        commands.indexWhere((run) => run.startsWith('flutter analyze'));

    expect(pubGet, isNonNegative);
    expect(format, greaterThan(pubGet));
    expect(analyze, greaterThan(format));
  });
}
