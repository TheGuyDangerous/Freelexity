import 'package:material_ui/material_ui.dart';

import 'image_mosaic.dart';
import 'thread_image.dart';

class ImageSection extends StatelessWidget {
  final List<Map<String, String?>> images;

  const ImageSection({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    return ImageMosaic(
      tiles: [for (final image in images) ThreadImage(image: image)],
    );
  }
}
