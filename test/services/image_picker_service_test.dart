import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/image_mime_type.dart';
import 'package:freelexity/services/image_picker_service.dart';
import 'package:image_picker/image_picker.dart';

import '../helpers/l10n.dart';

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

  LostDataResponse lost = LostDataResponse.empty();
  Exception? lostError;

  @override
  Future<LostDataResponse> retrieveLostData() async {
    if (lostError case final error?) throw error;
    return lost;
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

      expect(picker.calls.map((call) => call['source']), [
        ImageSource.camera,
        ImageSource.gallery,
      ]);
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

    test('takes the MIME type from the bytes over the file name', () async {
      // What image_picker returns for a scaled HEIC pick: JPEG bytes under
      // the original name.
      final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10]);
      final picker = FakeImagePicker(
        result: XFile.fromData(
          jpeg,
          mimeType: 'image/heic',
          path: '/cache/scaled_IMG_1.heic',
        ),
      );

      final image = await PluginImagePickerService(picker: picker)
          .pick(ImagePickSource.gallery);

      expect(image!.mimeType, 'image/jpeg');
    });

    test('returns null when the user cancels', () async {
      final image = await PluginImagePickerService(picker: FakeImagePicker())
          .pick(ImagePickSource.camera);

      expect(image, isNull);
    });

    test('turns a denied camera into a message for the user', () async {
      final picker = FakeImagePicker(
        error: PlatformException(code: 'camera_access_denied'),
      );

      await expectLater(
        PluginImagePickerService(picker: picker).pick(ImagePickSource.camera),
        throwsA(
          isA<ImagePickException>().having(
            (e) => e.message,
            'message',
            contains('allowed to use the camera'),
          ),
        ),
      );
    });

    test('reports other picker errors by source', () async {
      final picker = FakeImagePicker(error: PlatformException(code: 'boom'));

      await expectLater(
        PluginImagePickerService(picker: picker).pick(ImagePickSource.gallery),
        throwsA(
          isA<ImagePickException>().having(
            (e) => e.message,
            'message',
            'Could not open your photos.',
          ),
        ),
      );
    });
  });

  group('mimeTypeForBytes', () {
    Uint8List ascii(String text, [List<int> prefix = const []]) =>
        Uint8List.fromList([...prefix, ...text.codeUnits]);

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
      expect(
        mimeTypeForBytes(ascii('ftypheic', [0, 0, 0, 0x18])),
        'image/heic',
      );
      expect(
        mimeTypeForBytes(ascii('ftypmif1', [0, 0, 0, 0x18])),
        'image/heif',
      );
    });

    test('returns null for other or too short bytes', () {
      expect(mimeTypeForBytes(Uint8List.fromList([1, 2, 3, 4])), isNull);
      expect(mimeTypeForBytes(Uint8List(0)), isNull);
      expect(mimeTypeForBytes(Uint8List.fromList([0xFF, 0xD8])), isNull);
      expect(mimeTypeForBytes(ascii('RIFF\x00\x00\x00\x00WAVE')), isNull);
      expect(mimeTypeForBytes(ascii('ftypisom', [0, 0, 0, 0x18])), isNull);
      expect(mimeTypeForBytes(ascii('ftyp', [0, 0, 0, 0x18])), isNull);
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

  group('messages in the app language', () {
    Future<String> messageFor(String code, ImagePickSource source) async {
      final picker = FakeImagePicker(error: PlatformException(code: code));
      try {
        await PluginImagePickerService(picker: picker).pick(source);
      } on ImagePickException catch (e) {
        return e.message;
      }
      fail('no ImagePickException');
    }

    test('explains a denied camera in Spanish', () async {
      useLocale('es');

      expect(
        await messageFor('camera_access_denied', ImagePickSource.camera),
        'Freelexity no tiene permiso para usar la cámara. Permítelo en los ajustes del teléfono e inténtalo de nuevo.',
      );
    });

    test('explains a missing camera in French', () async {
      useLocale('fr');

      expect(
        await messageFor('no_available_camera', ImagePickSource.camera),
        "Cet appareil n'a pas d'appareil photo utilisable par Freelexity.",
      );
    });

    test('says the photos could not be opened in Hindi', () async {
      useLocale('hi');

      expect(
        await messageFor('boom', ImagePickSource.gallery),
        'आपकी फ़ोटो नहीं खुल सकीं।',
      );
    });
  });

  group('PluginImagePickerService.retrieveLost', () {
    test('reads the photo Android kept while the app was stopped', () async {
      final picker = FakeImagePicker()
        ..lost = LostDataResponse(
          file: XFile.fromData(
            Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
            path: 'IMG_1.heic',
          ),
          type: RetrieveType.image,
        );

      final image = await PluginImagePickerService(picker: picker)
          .retrieveLost();

      expect(image!.bytes, [0xFF, 0xD8, 0xFF, 0xE0]);
      expect(image.mimeType, 'image/jpeg');
    });

    test('has nothing when Android kept nothing or a video', () async {
      final picker = FakeImagePicker();
      expect(
        await PluginImagePickerService(picker: picker).retrieveLost(),
        isNull,
      );

      picker.lost = LostDataResponse(
        file: XFile.fromData(Uint8List.fromList([1]), path: 'clip.mp4'),
        type: RetrieveType.video,
      );
      expect(
        await PluginImagePickerService(picker: picker).retrieveLost(),
        isNull,
      );
    });

    test('a kept photo that cannot be read is no error', () async {
      final picker = FakeImagePicker()..lostError = MissingPluginException();

      expect(
        await PluginImagePickerService(picker: picker).retrieveLost(),
        isNull,
      );
    });

    test('only Android keeps photos for a stopped app', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final picker = FakeImagePicker()
        ..lost = LostDataResponse(
          file: XFile.fromData(Uint8List.fromList([1]), path: 'a.jpg'),
          type: RetrieveType.image,
        );

      expect(
        await PluginImagePickerService(picker: picker).retrieveLost(),
        isNull,
      );
    });
  });
}
