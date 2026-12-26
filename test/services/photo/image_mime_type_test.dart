import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/image_mime_type.dart';

Uint8List ascii(String text, [List<int> prefix = const []]) =>
    Uint8List.fromList([...prefix, ...text.codeUnits]);

void main() {
  test('knows the image formats by their signature', () {
    expect(
      mimeTypeForBytes(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xDB])),
      'image/jpeg',
    );
    expect(
      mimeTypeForBytes(
        Uint8List.fromList([
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0,
          0,
        ]),
      ),
      'image/png',
    );
    expect(mimeTypeForBytes(ascii('GIF89a')), 'image/gif');
    expect(
      mimeTypeForBytes(ascii('RIFF\x00\x00\x00\x00WEBPVP8 ')),
      'image/webp',
    );
    expect(mimeTypeForBytes(ascii('ftypheic', [0, 0, 0, 0x18])), 'image/heic');
    expect(mimeTypeForBytes(ascii('ftypmif1', [0, 0, 0, 0x18])), 'image/heif');
  });

  test('returns null for other or too short bytes', () {
    expect(mimeTypeForBytes(Uint8List.fromList([1, 2, 3, 4])), isNull);
    expect(mimeTypeForBytes(Uint8List(0)), isNull);
    expect(mimeTypeForBytes(Uint8List.fromList([0xFF, 0xD8])), isNull);
    expect(mimeTypeForBytes(ascii('RIFF\x00\x00\x00\x00WAVE')), isNull);
    expect(mimeTypeForBytes(ascii('ftypisom', [0, 0, 0, 0x18])), isNull);
    expect(mimeTypeForBytes(ascii('ftyp', [0, 0, 0, 0x18])), isNull);
  });

  test('knows the common image extensions', () {
    expect(mimeTypeForPath('a.png'), 'image/png');
    expect(mimeTypeForPath('a.webp'), 'image/webp');
    expect(mimeTypeForPath('a.gif'), 'image/gif');
    expect(mimeTypeForPath('a.heic'), 'image/heic');
    expect(mimeTypeForPath('a.jpeg'), 'image/jpeg');
  });

  test('uses JPEG for unknown or missing extensions', () {
    expect(mimeTypeForPath('photo'), 'image/jpeg');
    expect(mimeTypeForPath('photo.bin'), 'image/jpeg');
  });
}
