import 'package:material_ui/material_ui.dart';

import '../../../utils/reduced_motion.dart';

class SoftSwap extends StatelessWidget {
  final Widget child;

  const SoftSwap({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final duration = Duration(milliseconds: isMotionReduced(context) ? 0 : 250);

    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.topStart,
      child: AnimatedSwitcher(
        duration: duration,
        layoutBuilder: (child, leaving) => Stack(
          children: [
            for (final old in leaving)
              Positioned(top: 0, left: 0, right: 0, child: old),
            ?child,
          ],
        ),
        child: child,
      ),
    );
  }
}
