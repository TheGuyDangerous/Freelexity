import 'package:material_ui/material_ui.dart';

import 'skeleton_box.dart';

class SkeletonLine extends StatelessWidget {
  final TextStyle? style;
  final double part;

  const SkeletonLine({super.key, required this.style, this.part = 1});

  static double heightOf(BuildContext context, TextStyle? style) {
    final size = MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 14);
    return size * (style?.height ?? 1.4);
  }

  @override
  Widget build(BuildContext context) {
    final height = heightOf(context, style);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: FractionallySizedBox(
        widthFactor: part,
        heightFactor: 0.5,
        alignment: AlignmentDirectional.centerStart,
        child: const SkeletonBox(),
      ),
    );
  }
}
