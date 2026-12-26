import 'package:material_ui/material_ui.dart';

import '../../common/skeleton/skeleton_box.dart';
import 'image_mosaic.dart';

class ImageSectionSkeleton extends StatelessWidget {
  const ImageSectionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ImageMosaic(tiles: List.filled(5, const SkeletonBox(radius: 12)));
  }
}
