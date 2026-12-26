import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

import '../helpers/platform/app_icon_config.dart';

void main() {
  test('pubspec.yaml generates an opaque iOS icon in the Android colour', () {
    expect(iconConfig['ios'], isTrue);
    expect(iconConfig['remove_alpha_ios'], isTrue);
    expect(iconConfig['background_color_ios'], iconBackground);
    expect(File(iconConfig['image_path_ios'] as String).existsSync(), isTrue);
  });

  test('the Android adaptive icon keeps its background colour', () {
    expect(
      File('android/app/src/main/res/values/colors.xml').readAsStringSync(),
      contains('<color name="ic_launcher_background">$iconBackground</color>'),
    );
  });

  for (final storyboard in ['LaunchScreen', 'Main']) {
    test('$storyboard starts on the icon background, not white', () {
      final color =
          XmlDocument.parse(
                File('ios/Runner/Base.lproj/$storyboard.storyboard')
                    .readAsStringSync(),
              )
              .findAllElements('color')
              .singleWhere((e) => e.getAttribute('key') == 'backgroundColor');
      int channel(String name) =>
          (double.parse(color.getAttribute(name)!) * 255).round();
      expect(
        0xFF000000 |
            channel('red') << 16 |
            channel('green') << 8 |
            channel('blue'),
        iconBackgroundArgb,
      );
    });
  }
}
