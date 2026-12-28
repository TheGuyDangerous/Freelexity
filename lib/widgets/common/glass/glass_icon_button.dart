import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_style.dart';
import 'native_part.dart';

class GlassIconButton extends StatelessWidget {
  static const double size = 44;
  static const double _margin = 16;

  static double? get barWidth =>
      LiquidGlass.isAvailable ? size + 2 * _margin : null;

  static EdgeInsetsGeometry? get barPadding => LiquidGlass.isAvailable
      ? const EdgeInsetsDirectional.only(end: _margin)
      : null;

  final String? symbol;
  final IconData? icon;
  final String label;
  final VoidCallback? onPressed;
  final GlassStyle style;
  final Color? color;
  final Widget fallback;

  const GlassIconButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.fallback,
    this.symbol,
    this.icon,
    this.style = GlassStyle.regular,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;

    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: size,
        child: NativePart(
          type: 'button',
          look: {
            'symbol': symbol,
            'icon': icon?.codePoint,
            'label': label,
            'style': style.name,
            'color': color?.toARGB32(),
            'isEnabled': onPressed != null,
          },
          onChanged: (_) => onPressed?.call(),
        ),
      ),
    );
  }
}
