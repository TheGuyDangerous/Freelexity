import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:image_picker/image_picker.dart';

/// An [ImagePicker] that records how it was asked and returns [result].
class FakeImagePicker extends ImagePicker {
  FakeImagePicker({this.result, this.error});

  final XFile? result;
  final PlatformException? error;
  final calls = <Map<String, Object?>>[];

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    calls.add({
      'source': source,
      'maxWidth': maxWidth,
      'maxHeight': maxHeight,
      'imageQuality': imageQuality,
      'requestFullMetadata': requestFullMetadata,
    });
    if (error != null) throw error!;
    return result;
  }
}

void main() {
  final bytes = Uint8List.fromList([1, 2, 3, 4]);

  group('PluginImagePickerService', () {
    test('opens the camera or the gallery for the source', () async {
      final picker = FakeImagePicker();
      final service = PluginImagePickerService(picker: picker);

      await service.pick(ImagePickSource.camera);
      await service.pick(ImagePickSource.gallery);

      expect(picker.calls.map((call) => call['source']),
          [ImageSource.camera, ImageSource.gallery]);
    });

    test('asks for a scaled down photo without metadata', () async {
      final picker = FakeImagePicker();
      await PluginImagePickerService(picker: picker)
          .pick(ImagePickSource.gallery);

      expect(picker.calls.single, {
        'source': ImageSource.gallery,
        'maxWidth': PluginImagePickerService.maxDimension,
        'maxHeight': PluginImagePickerService.maxDimension,
        'imageQuality': PluginImagePickerService.imageQuality,
        'requestFullMetadata': false,
      });
    });

    test('returns the bytes and MIME type of the picked photo', () async {
      final picker = FakeImagePicker(
        result: XFile.fromData(bytes, mimeType: 'image/webp', path: 'a.jpg'),
      );

      final image = await PluginImagePickerService(picker: picker)
          .pick(ImagePickSource.camera);

      expect(image!.bytes, bytes);
      expect(image.mimeType, 'image/webp');
    });

    test('falls back to the file extension for the MIME type', () async {
      final picker = FakeImagePicker(
        result: XFile.fromData(bytes, path: '/cache/scaled_photo.PNG'),
      );

      final image = await PluginImagePickerService(picker: picker)
          .pick(ImagePickSource.gallery);

      expect(image!.mimeType, 'image/png');
    });

    test('returns null when the user cancels', () async {
      final image = await PluginImagePickerService(picker: FakeImagePicker())
          .pick(ImagePickSource.camera);

      expect(image, isNull);
    });

    test('turns a denied camera into a message for the user', () async {
      final picker = FakeImagePicker(
          error: PlatformException(code: 'camera_access_denied'));

      await expectLater(
        PluginImagePickerService(picker: picker).pick(ImagePickSource.camera),
        throwsA(isA<ImagePickException>().having((e) => e.message, 'message',
            contains('allowed to use the camera'))),
      );
    });

    test('reports other picker errors by source', () async {
      final picker = FakeImagePicker(error: PlatformException(code: 'boom'));

      await expectLater(
        PluginImagePickerService(picker: picker).pick(ImagePickSource.gallery),
        throwsA(isA<ImagePickException>().having(
            (e) => e.message, 'message', 'Could not open your photos.')),
      );
    });
  });

  group('mimeTypeForPath', () {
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
  });
}
