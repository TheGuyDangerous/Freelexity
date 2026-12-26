import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/image_picker_service.dart';
import 'package:image_picker/image_picker.dart';

import '../../helpers/photo/fake_image_picker.dart';

void main() {
  test('reads the photo Android kept while the app was stopped', () async {
    final picker = FakeImagePicker()
      ..lost = LostDataResponse(
        file: XFile.fromData(
          Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
          path: 'IMG_1.heic',
        ),
        type: RetrieveType.image,
      );

    final image = await PluginImagePickerService(picker: picker).retrieveLost();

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
}
