import 'package:material_ui/material_ui.dart';

import 'image_grid.dart';
import 'thread_image.dart';

class ImageSection extends StatelessWidget {
  final List<Map<String, String?>> images;

  const ImageSection({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 200,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
              child: ThreadImage(image: images.first),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 16),
              child: ImageGrid(images: images.skip(1).take(4).toList()),
            ),
          ),
        ],
      ),
    );
  }
}
