import 'package:material_ui/material_ui.dart';

import '../../common/skeleton/skeleton_box.dart';
import '../../common/skeleton/skeleton_line.dart';
import 'source_card_frame.dart';

class SourceCardSkeleton extends StatelessWidget {
  const SourceCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return SourceCardFrame(
      icon: const SkeletonBox(width: 24, height: 24, radius: 12),
      title: SkeletonLine(style: texts.bodyMedium, part: 0.9),
      site: SkeletonLine(style: texts.bodySmall, part: 0.5),
    );
  }
}
