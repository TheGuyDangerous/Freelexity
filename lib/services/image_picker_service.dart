import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'image_mime_type.dart';
import 'image_pick_messages.dart';
import 'picked_image.dart';

export 'picked_image.dart';

class ImagePickException implements Exception {
  final String message;

  const ImagePickException(this.message);

  @override
  String toString() => 'ImagePickException: $message';
}

abstract interface class ImagePickerService {
  Future<PickedImage?> pick(ImagePickSource source);

  Future<PickedImage?> retrieveLost();
}

class PluginImagePickerService implements ImagePickerService {
  static const double maxDimension = 1280;
  static const int imageQuality = 80;

  final ImagePicker _picker;

  PluginImagePickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  @override
  Future<PickedImage?> pick(ImagePickSource source) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: source == ImagePickSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: maxDimension,
        maxHeight: maxDimension,
        imageQuality: imageQuality,
        requestFullMetadata: false,
      );
    } on PlatformException catch (error) {
      throw ImagePickException(imagePickMessage(error.code, source));
    }
    return file == null ? null : _read(file);
  }

  @override
  Future<PickedImage?> retrieveLost() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final lost = await _picker.retrieveLostData();
      if (lost.isEmpty || lost.type == RetrieveType.video) return null;
      final file = lost.file ?? lost.files?.firstOrNull;
      return file == null ? null : await _read(file);
    } on Exception catch (e) {
      debugPrint('Could not read the photo Android kept: $e');
      return null;
    } on UnimplementedError {
      return null;
    }
  }

  Future<PickedImage> _read(XFile file) async {
    final bytes = await file.readAsBytes();
    return PickedImage(
      bytes: bytes,
      mimeType:
          mimeTypeForBytes(bytes) ??
          file.mimeType ??
          mimeTypeForPath(file.path),
    );
  }
}
