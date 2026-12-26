import '../../../l10n/l10n.dart';
import 'vision_target.dart';

class NoPhotoModelException implements Exception {
  const NoPhotoModelException();
}

class ImageQueryException implements Exception {
  final String message;

  const ImageQueryException(this.message);

  @override
  String toString() => 'ImageQueryException: $message';
}

String failedRequestMessage(VisionTarget target, int statusCode) {
  final l10n = L10n.current;
  return switch (statusCode) {
    401 || 403 => l10n.localServerRefused(target.url.origin, '$statusCode'),
    _ => l10n.photoSearchLocalFailed(target.model),
  };
}
