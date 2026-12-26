import 'image_picker_service.dart';
import 'picked_image.dart';
import 'query/image_query_errors.dart';
import 'query/image_query_service.dart';

class ImageSearchService {
  ImageSearchService({ImagePickerService? picker, ImageQueryService? describer})
    : _picker = picker ?? PluginImagePickerService(),
      _describer = describer ?? ImageQueryService();

  final ImagePickerService _picker;
  final ImageQueryService _describer;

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
