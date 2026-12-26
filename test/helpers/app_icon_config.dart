import 'dart:io';

import 'package:yaml/yaml.dart';

final YamlMap iconConfig =
    (loadYaml(File('pubspec.yaml').readAsStringSync())
            as YamlMap)['flutter_icons']
        as YamlMap;

final String iconBackground = iconConfig['adaptive_icon_background'] as String;

final int iconBackgroundArgb =
    0xFF000000 | int.parse(iconBackground.substring(1), radix: 16);
