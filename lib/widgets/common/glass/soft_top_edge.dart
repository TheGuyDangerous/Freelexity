import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class SoftTopEdge extends StatelessWidget {
  final Widget child;
  final Color? color;

  const SoftTopEdge({super.key, required this.child, this.color});

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return child;
    final page = color ?? Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top + 16,
          child: NativePart(
            type: 'edge',
            look: {'color': page.toARGB32(), 'solid': 0.78},
          ),
        ),
      ],
    );
  }
}
