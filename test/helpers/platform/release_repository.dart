import 'dart:io';

import 'package:yaml/yaml.dart';

import 'git_shell.dart';
import 'workflow_step.dart';

class ReleaseRepository {
  final Directory temp = Directory.systemTemp.createTempSync('release');
  late final String origin = '${temp.path}/origin.git';

  ReleaseRepository() {
    run('git init -q --bare -b main "$origin"', temp.path);
    final clone = Directory(temp.path).createTempSync('seed').path;
    run(
      'git init -q -b main && printf "name: app\\nversion: 0.9.8+1\\n" > pubspec.yaml && '
      'git add . && git commit -qm Start && '
      'git tag v0.28 && git tag v.v.1 && '
      'printf "name: app\\nversion: 0.9.9+2\\n" > pubspec.yaml && '
      'git commit -qam Bump && git tag v0.9.9 && '
      'git push -q "$origin" main --tags',
      clone,
    );
  }

  String checkout(String ref) {
    final clone = Directory(temp.path).createTempSync('clone').path;
    run('git clone -q "$origin" . && git checkout -q "$ref"', clone);
    return clone;
  }

  String merge(String file) => run(
    'touch $file && git add . && git commit -qm "Add $file" && '
    'git push -q origin HEAD:main && git rev-parse HEAD',
    checkout('main'),
  );

  Map<String, String> version(String commit, {required int runNumber}) {
    final outputs = File('${temp.path}/outputs')..writeAsStringSync('');
    run(
      workflowStep('version', 'Next version')['run'] as String,
      checkout(commit),
      {'GITHUB_OUTPUT': outputs.path, 'GITHUB_RUN_NUMBER': '$runNumber'},
    );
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

  void publish(Map<String, String> version, String commit, {bool tag = true}) {
    final checkoutStep =
        ((releaseJobs['publish'] as YamlMap)['steps'] as YamlList).first
            as YamlMap;
    final ref = (checkoutStep['with'] as YamlMap)['ref'];
    final clone = checkout(ref as String? ?? commit);
    final outputs = File('${temp.path}/outputs')..writeAsStringSync('');
    run(
      workflowStep('publish', 'version bump')['run'] as String,
      clone,
      publishEnvironment(version),
    );
    final sha = outputs.readAsStringSync().trim().split('sha=').last;
    if (tag) {
      run(
        'git tag v${version['name']} $sha && git push -q origin --tags',
        clone,
      );
    }
  }

  String versionOnMain() =>
      run("sed -n 's/^version: //p' pubspec.yaml", checkout('main'));

  void deleteFiles() => temp.deleteSync(recursive: true);
}
