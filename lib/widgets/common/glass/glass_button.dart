import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_button_space.dart';
import 'glass_style.dart';
import 'native_part.dart';

class GlassButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GlassStyle style;
  final bool isBusy;
  final bool isDestructive;
  final Widget fallback;

  const GlassButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.fallback,
    this.icon,
    this.style = GlassStyle.regular,
    this.isBusy = false,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;
    final textScaler = MediaQuery.textScalerOf(context);

    return Stack(
      fit: StackFit.passthrough,
      children: [
        GlassButtonSpace(text: text, hasIcon: icon != null),
        Positioned.fill(
          child: NativePart(
            type: 'button',
            look: {
              'text': text,
              'label': text,
              'icon': icon?.codePoint,
              'size': textScaler.scale(GlassButtonSpace.fontSize),
              'style': style.name,
              'isEnabled': onPressed != null,
              'isBusy': isBusy,
              'isDestructive': isDestructive,
            },
            onChanged: (_) => onPressed?.call(),
          ),
        ),
      ],
    );
  }
}
