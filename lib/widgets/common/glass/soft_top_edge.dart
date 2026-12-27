import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

class SoftTopEdge extends StatelessWidget {
  final Widget child;

  const SoftTopEdge({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return child;
    final page = Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top + 16,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [page, page.withValues(alpha: 0)],
                  stops: const [0.78, 1],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
