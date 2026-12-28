import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'native_part.dart';

class GlassColorRow extends StatelessWidget {
  final String label;
  final List<Color> colors;
  final Color selected;
  final ValueChanged<Color> onSelected;
  final Widget child;

  const GlassColorRow({
    super.key,
    required this.label,
    required this.colors,
    required this.selected,
    required this.onSelected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return child;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        ExcludeSemantics(child: child),
        Positioned.fill(
          child: NativePart(
            type: 'colors',
            look: {
              'label': label,
              'colors': [for (final color in colors) color.toARGB32()],
              'selected': selected.toARGB32(),
            },
            onChanged: (index) => onSelected(colors[index! as int]),
          ),
        ),
      ],
    );
  }
}
