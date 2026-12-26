import 'package:material_ui/material_ui.dart';

import 'image_placeholder.dart';
import 'thread_image.dart';

class ImageGrid extends StatelessWidget {
  final List<Map<String, String?>> images;

  const ImageGrid({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        childAspectRatio:
            (constraints.maxWidth - 8) / (constraints.maxHeight - 8),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        padding: EdgeInsets.zero,
        children: images.isEmpty
            ? List.generate(4, (_) => const ImagePlaceholder())
            : [for (final image in images) ThreadImage(image: image)],
      ),
    );
  }
}
