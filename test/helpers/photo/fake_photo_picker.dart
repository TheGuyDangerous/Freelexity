import 'dart:typed_data';

import 'package:freelexity/services/photo/image_picker_service.dart';
import 'package:freelexity/services/photo/picked_image.dart';

final testPhoto = PickedImage(
  bytes: Uint8List.fromList([9, 8, 7]),
  mimeType: 'image/png',
);

class FakePhotoPicker implements ImagePickerService {
  PickedImage? image;
  PickedImage? lost;
  Object? error;
  int lostReads = 0;
  final sources = <ImagePickSource>[];

  FakePhotoPicker({this.image, this.lost, this.error});

  @override
  Future<PickedImage?> pick(ImagePickSource source) async {
    sources.add(source);
    if (error != null) throw error!;
    return image;
  }

  @override
  Future<PickedImage?> retrieveLost() async {
    lostReads++;
    final image = lost;
    lost = null;
    return image;
  }
}
