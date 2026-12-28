import 'package:material_ui/material_ui.dart';

import 'glass_sheet_handle.dart';
import 'glass_surface.dart';

class GlassSheet extends StatelessWidget {
  static const double _radius = 38;

  final Widget child;

  const GlassSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: GlassSurface(
        radius: _radius,
        color: page.withValues(alpha: 0.6),
        fallback: child,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlassSheetHandle(),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
