import 'package:material_ui/material_ui.dart';

import 'shimmer.dart';
import 'skeleton_painter.dart';

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;

  const SkeletonBox({super.key, this.width, this.height, this.radius = 4});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return CustomPaint(
      painter: SkeletonPainter(
        context: context,
        wave: Shimmer.of(context) ?? kAlwaysDismissedAnimation,
        color: color.withValues(alpha: 0.08),
        highlight: color.withValues(alpha: 0.16),
        radius: radius,
        screenWidth: MediaQuery.sizeOf(context).width,
      ),
      child: SizedBox(width: width, height: height),
    );
  }
}
