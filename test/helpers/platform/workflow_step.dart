import 'dart:io';

import 'package:yaml/yaml.dart';

final YamlMap releaseJobs =
    (loadYaml(
          File('.github/workflows/build_and_release.yml').readAsStringSync(),
        ) as YamlMap)['jobs']
        as YamlMap;

YamlMap workflowStep(String job, String name) =>
    ((releaseJobs[job] as YamlMap)['steps'] as YamlList)
        .cast<YamlMap>()
        .singleWhere((step) => '${step['name']}'.contains(name));
