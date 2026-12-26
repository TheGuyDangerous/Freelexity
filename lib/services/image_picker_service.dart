import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/l10n.dart';
import '../utils/constants.dart';

/// Where a photo for a photo search comes from.
enum ImagePickSource { camera, gallery }

/// An image the user picked, ready to send to a vision model.
class PickedImage {
  const PickedImage({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;
}

/// The camera or the gallery could not be opened. [message] is meant for the
/// user, in the app's language.
class ImagePickException implements Exception {
  const ImagePickException(this.message);

  final String message;

  @override
  String toString() => 'ImagePickException: $message';
}

/// Lets the user take or pick a photo.
///
/// The app uses [PluginImagePickerService]; tests hand in a fake.
abstract interface class ImagePickerService {
  /// The photo the user took or picked, or `null` when they cancelled.
  ///
  /// Throws [ImagePickException] when the camera or gallery cannot be used.
  Future<PickedImage?> pick(ImagePickSource source);

  /// The photo a camera or gallery returned while Android had stopped the
  /// app to free memory, or `null`. Android only; once read it is gone.
  Future<PickedImage?> retrieveLost();
}

/// Takes or picks photos with `image_picker`.
///
/// Photos are scaled down to [maxDimension] and re-compressed, which keeps
/// them well inside what a vision model accepts and quick to upload.
class PluginImagePickerService implements ImagePickerService {
  PluginImagePickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  static const double maxDimension = 1280;
  static const int imageQuality = 80;

  final ImagePicker _picker;

  @override
  Future<PickedImage?> pick(ImagePickSource source) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: switch (source) {
          ImagePickSource.camera => ImageSource.camera,
          ImagePickSource.gallery => ImageSource.gallery,
        },
        maxWidth: maxDimension,
        maxHeight: maxDimension,
        imageQuality: imageQuality,
        requestFullMetadata: false,
      );
    } on PlatformException catch (error) {
      throw ImagePickException(_messageFor(error, source));
    }
    if (file == null) return null;
    return _read(file);
  }

  @override
  Future<PickedImage?> retrieveLost() async {
    // Only Android stops the app while the camera is open and keeps the
    // result for the next start.
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    // Nothing to bother the user with when the kept photo cannot be read:
    // they did not just ask for anything.
    try {
      final lost = await _picker.retrieveLostData();
      if (lost.isEmpty || lost.type == RetrieveType.video) return null;
      final file = lost.file ?? lost.files?.firstOrNull;
      if (file == null) return null;
      return await _read(file);
    } on Exception catch (e) {
      debugPrint('Could not read the photo Android kept: $e');
      return null;
    } on UnimplementedError {
      return null;
    }
  }

  static Future<PickedImage> _read(XFile file) async {
    final bytes = await file.readAsBytes();
    return PickedImage(
      bytes: bytes,
      // The bytes first: a scaled photo keeps its original name, so a .heic
      // or .webp pick usually holds a JPEG.
      mimeType:
          mimeTypeForBytes(bytes) ??
          file.mimeType ??
          mimeTypeForPath(file.path),
    );
  }
}

String _messageFor(PlatformException error, ImagePickSource source) {
  switch (error.code) {
    case 'camera_access_denied':
      return L10n.current.photoCameraDenied(AppConstants.appName);
    case 'photo_access_denied':
      return L10n.current.photoGalleryDenied(AppConstants.appName);
    case 'no_available_camera':
      return L10n.current.photoNoCamera(AppConstants.appName);
  }
  return switch (source) {
    ImagePickSource.camera => L10n.current.photoCameraFailed,
    ImagePickSource.gallery => L10n.current.photoGalleryFailed,
  };
}

/// The image MIME type the first bytes of [bytes] show, or `null` for a
/// format this does not know.
///
/// image_picker scales a photo by decoding it and saving it again as JPEG
/// (PNG when it has transparency) under its original file name, so the name
/// often does not match the bytes.
String? mimeTypeForBytes(Uint8List bytes) {
  bool hasAt(int offset, List<int> signature) {
    if (bytes.length < offset + signature.length) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[offset + i] != signature[i]) return false;
    }
    return true;
  }

  if (hasAt(0, const [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
  if (hasAt(0, const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
    return 'image/png';
  }
  if (hasAt(0, 'GIF8'.codeUnits)) return 'image/gif';
  if (hasAt(0, 'RIFF'.codeUnits) && hasAt(8, 'WEBP'.codeUnits)) {
    return 'image/webp';
  }
  if (hasAt(4, 'ftyp'.codeUnits) && bytes.length >= 12) {
    final brand = String.fromCharCodes(bytes.sublist(8, 12));
    if (const {'heic', 'heix', 'hevc', 'hevx'}.contains(brand)) {
      return 'image/heic';
    }
    if (const {'mif1', 'msf1', 'heif'}.contains(brand)) return 'image/heif';
  }
  return null;
}

/// The image MIME type for a file name, by its extension. JPEG when unknown,
/// since that is what the camera produces.
String mimeTypeForPath(String path) {
  final dot = path.lastIndexOf('.');
  final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
  return switch (extension) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    'gif' => 'image/gif',
    'heic' => 'image/heic',
    'heif' => 'image/heif',
    _ => 'image/jpeg',
  };
}
