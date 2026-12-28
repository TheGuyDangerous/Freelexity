import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_menu_item.dart';
import 'glass_style.dart';
import 'native_part.dart';

class GlassMenuRow<T> extends StatelessWidget {
  final String label;
  final String value;
  final List<GlassMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final double inset;
  final Widget child;
  final Widget fallback;

  const GlassMenuRow({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onSelected,
    required this.child,
    required this.fallback,
    this.inset = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        ExcludeSemantics(child: child),
        Positioned.fill(
          child: NativePart(
            type: 'button',
            look: {
              'label': label,
              'value': value,
              'style': GlassStyle.row.name,
              'inset': inset,
              'isEnabled': items.isNotEmpty,
              'menu': [for (final item in items) item.look],
            },
            onChanged: (index) {
              if (index is int) onSelected(items[index].value);
            },
          ),
        ),
      ],
    );
  }
}
