import '../../l10n/l10n.dart';
import '../../utils/constants.dart';
import 'picked_image.dart';

String imagePickMessage(String errorCode, ImagePickSource source) {
  final l10n = L10n.current;
  return switch (errorCode) {
    'camera_access_denied' => l10n.photoCameraDenied(AppConstants.appName),
    'photo_access_denied' => l10n.photoGalleryDenied(AppConstants.appName),
    'no_available_camera' => l10n.photoNoCamera(AppConstants.appName),
    _ when source == ImagePickSource.camera => l10n.photoCameraFailed,
    _ => l10n.photoGalleryFailed,
  };
}
