import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

class DecodedImage {
  const DecodedImage(this.width, this.height, this.rgba);

  final int width;
  final int height;
  final Uint8List rgba;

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

bool hasAlphaChannel(String path) =>
    const {4, 6}.contains(File(path).readAsBytesSync()[25]);
