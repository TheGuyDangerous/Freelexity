import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class GlassSurface extends StatelessWidget {
  final double? radius;
  final Widget child;
  final Widget fallback;

  const GlassSurface({
    super.key,
    required this.child,
    required this.fallback,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: NativePart(type: 'surface', look: {'radius': radius}),
        ),
        child,
      ],
    );
  }
}
