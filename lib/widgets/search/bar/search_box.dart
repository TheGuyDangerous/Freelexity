import 'package:material_ui/material_ui.dart';

import '../../common/glass/glass_surface.dart';

class SearchBox extends StatelessWidget {
  static const double _radius = 30;

  final Widget child;
  final VoidCallback? onTap;

  const SearchBox({super.key, required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassSurface(
      radius: _radius,
      fallback: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: child,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(8), child: child),
      ),
    );
  }
}
