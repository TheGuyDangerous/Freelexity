import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/platform/app_icon_config.dart';
import '../helpers/platform/decoded_image.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const iconSet = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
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

  test('every icon is opaque with the dark background to the edges', () async {
    for (final image in images) {
      final path = '$iconSet/${image['filename']}';
      expect(hasAlphaChannel(path), isFalse, reason: path);
      final icon = await decode(path);
      final last = icon.width - 1;
      for (final (x, y) in [(0, 0), (last, 0), (0, last), (last, last)]) {
        expect(icon.at(x, y), iconBackgroundArgb, reason: '$path at $x,$y');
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
    expect(white / (icon.width * icon.height), inInclusiveRange(0.15, 0.35));
  });
}
