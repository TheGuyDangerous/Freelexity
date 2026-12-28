import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class SoftBottomEdge extends StatelessWidget {
  static const double _besideTheBar = 50;
  static const double _fade = 52;

  final Widget child;

  const SoftBottomEdge({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return child;
    final page = Theme.of(context).scaffoldBackgroundColor;

    final height = max(
      _fade,
      MediaQuery.paddingOf(context).bottom - _besideTheBar,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: height,
          child: NativePart(
            type: 'edge',
            look: {
              'color': page.toARGB32(),
              'solid': 1 - _fade / height,
              'isBottom': true,
            },
          ),
        ),
      ],
    );
  }
}
