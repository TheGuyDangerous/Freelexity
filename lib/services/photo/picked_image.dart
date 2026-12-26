import 'dart:typed_data';

enum ImagePickSource { camera, gallery }

class PickedImage {
  final Uint8List bytes;
  final String mimeType;

  const PickedImage({required this.bytes, required this.mimeType});
}
