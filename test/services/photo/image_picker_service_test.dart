import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/image_picker_service.dart';
import 'package:image_picker/image_picker.dart';

import '../../helpers/photo/fake_image_picker.dart';

import 'package:freelexity/services/photo/picked_image.dart';

void main() {
  final bytes = Uint8List.fromList([1, 2, 3, 4]);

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
}
