import '../../../l10n/l10n.dart';
import 'vision_target.dart';

class MissingGroqApiKeyException implements Exception {
  const MissingGroqApiKeyException();

  @override
  String toString() => 'MissingGroqApiKeyException: no Groq API key is set';
}

class ImageQueryException implements Exception {
  final String message;

  const ImageQueryException(this.message);

  @override
  String toString() => 'ImageQueryException: $message';
}

String unreachableMessage(VisionTarget target) {
  return target.isLocal
      ? L10n.current.localServerUnreachable(target.url.origin)
      : L10n.current.photoSearchUnreachable;
}

String failedRequestMessage(VisionTarget target, int statusCode) {
  final l10n = L10n.current;
  if (target.isLocal) {
    return switch (statusCode) {
      401 || 403 => l10n.localServerRefused(target.url.origin, '$statusCode'),
      _ => l10n.photoSearchLocalFailed(target.model),
    };
  }
  return switch (statusCode) {
    401 => l10n.photoSearchKeyRejected,
    413 => l10n.photoSearchTooLarge,
    429 => l10n.photoSearchRateLimited,
    _ => l10n.photoSearchUnreadable('$statusCode'),
  };
}
