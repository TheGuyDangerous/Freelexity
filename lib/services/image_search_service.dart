import 'image_picker_service.dart';
import 'image_query_service.dart';

/// Turns a photo the user takes or picks into a search query: the camera
/// and gallery quick actions.
class ImageSearchService {
  ImageSearchService({
    ImagePickerService? picker,
    ImageQueryService? describer,
  })  : _picker = picker ?? PluginImagePickerService(),
        _describer = describer ?? ImageQueryService();

  final ImagePickerService _picker;
  final ImageQueryService _describer;

  /// Lets the user take or pick a photo from [source] and returns a search
  /// query for it, or `null` when they cancel.
  ///
  /// Throws [MissingGroqApiKeyException] before opening the camera or the
  /// gallery when there is no Groq key and no local server to read the
  /// photo, so nobody takes a photo for nothing,
  /// [ImagePickException] when the camera or gallery cannot be opened and
  /// [ImageQueryException] when the photo cannot be described.
  /// [onPicked] runs once there is a photo, while Groq is looking at it.
  Future<String?> queryFromImage(
    ImagePickSource source, {
    void Function()? onPicked,
  }) async {
    if (!await _describer.canDescribe()) {
      throw const MissingGroqApiKeyException();
    }
    final image = await _picker.pick(source);
    if (image == null) return null;
    onPicked?.call();
    return _describer.describe(image.bytes, mimeType: image.mimeType);
  }

  /// A search query for the photo Android kept when it stopped the app
  /// while the camera or gallery was open, or `null` when there is none.
  ///
  /// Throws like [queryFromImage] once there is a photo.
  Future<String?> queryFromLostImage({void Function()? onPicked}) async {
    final image = await _picker.retrieveLost();
    if (image == null) return null;
    if (!await _describer.canDescribe()) {
      throw const MissingGroqApiKeyException();
    }
    onPicked?.call();
    return _describer.describe(image.bytes, mimeType: image.mimeType);
  }
}
