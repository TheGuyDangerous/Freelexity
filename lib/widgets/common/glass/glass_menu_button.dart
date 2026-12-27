import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_icon_button.dart';
import 'glass_menu_item.dart';
import 'glass_style.dart';
import 'native_part.dart';

class GlassMenuButton<T> extends StatelessWidget {
  final String symbol;
  final String label;
  final List<GlassMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final GlassStyle style;
  final Widget fallback;

  const GlassMenuButton({
    super.key,
    required this.symbol,
    required this.label,
    required this.items,
    required this.onSelected,
    required this.fallback,
    this.style = GlassStyle.regular,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;

    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: GlassIconButton.size,
        child: NativePart(
          type: 'button',
          look: {
            'symbol': symbol,
            'label': label,
            'style': style.name,
            'isEnabled': true,
            'menu': [for (final item in items) item.look],
          },
          onChanged: (index) {
            if (index is int) onSelected(items[index].value);
          },
        ),
      ),
    );
  }
}
