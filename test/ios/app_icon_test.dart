import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';
import 'package:yaml/yaml.dart';

const iconSet = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

class DecodedImage {
  const DecodedImage(this.width, this.height, this.rgba);

  final int width;
  final int height;
  final Uint8List rgba;

  /// The colour of a pixel as 0xAARRGGBB.
  int at(int x, int y) {
    final i = (y * width + x) * 4;
    return rgba[i + 3] << 24 | rgba[i] << 16 | rgba[i + 1] << 8 | rgba[i + 2];
  }
}

Future<DecodedImage> decode(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return DecodedImage(image.width, image.height, data!.buffer.asUint8List());
}

/// Whether a PNG stores an alpha channel, read from the colour type in its
/// header.
bool hasAlphaChannel(String path) =>
    const {4, 6}.contains(File(path).readAsBytesSync()[25]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final config =
      (loadYaml(File('pubspec.yaml').readAsStringSync())
              as YamlMap)['flutter_icons']
          as YamlMap;
  final background = config['adaptive_icon_background'] as String;
  final backgroundArgb =
      0xFF000000 | int.parse(background.substring(1), radix: 16);

  test('pubspec.yaml generates an opaque iOS icon in the Android colour', () {
    expect(config['ios'], isTrue);
    expect(config['remove_alpha_ios'], isTrue);
    expect(config['background_color_ios'], background);
    expect(File(config['image_path_ios'] as String).existsSync(), isTrue);
  });

  test('the Android adaptive icon keeps its background colour', () {
    expect(
      File('android/app/src/main/res/values/colors.xml').readAsStringSync(),
      contains('<color name="ic_launcher_background">$background</color>'),
    );
  });

  final images =
      ((jsonDecode(File('$iconSet/Contents.json').readAsStringSync())
                  as Map<String, dynamic>)['images']
              as List)
          .cast<Map<String, dynamic>>();

  test('the icon set has a file of the right size in every slot', () async {
    expect(images, isNotEmpty);
    for (final image in images) {
      final name = image['filename'] as String;
      final points = double.parse((image['size'] as String).split('x').first);
      final scale = int.parse((image['scale'] as String).replaceAll('x', ''));
      final icon = await decode('$iconSet/$name');
      expect(
        (icon.width, icon.height),
        ((points * scale).round(), (points * scale).round()),
        reason: name,
      );
    }
  });

  // The App Store and iOS want opaque icons.
  test('every icon is opaque with the dark background to the edges', () async {
    for (final image in images) {
      final path = '$iconSet/${image['filename']}';
      expect(hasAlphaChannel(path), isFalse, reason: path);
      final icon = await decode(path);
      final last = icon.width - 1;
      for (final (x, y) in [(0, 0), (last, 0), (0, last), (last, last)]) {
        expect(icon.at(x, y), backgroundArgb, reason: '$path at $x,$y');
      }
    }
  });

  test('the icon shows the white logo, without coloured edges', () async {
    final icon = await decode('$iconSet/Icon-App-1024x1024@1x.png');
    var white = 0;
    var coloured = 0;
    for (var i = 0; i < icon.rgba.length; i += 4) {
      final (r, g, b) = (icon.rgba[i], icon.rgba[i + 1], icon.rgba[i + 2]);
      if (r != g || g != b) coloured++;
      if (r == 0xFF && g == 0xFF && b == 0xFF) white++;
    }
    expect(coloured, 0);
    // The logo covers about a fifth of the icon; Flutter's default covers none.
    expect(white / (icon.width * icon.height), inInclusiveRange(0.15, 0.35));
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
        backgroundArgb,
      );
    });
  }
}
