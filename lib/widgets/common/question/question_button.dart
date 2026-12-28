import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart';

import '../../../theme/readable_accent.dart';
import '../../../utils/liquid_glass.dart';
import '../glass/glass_icon_button.dart';
import '../glass/glass_style.dart';

class QuestionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isFilled;
  final VoidCallback? onPressed;

  const QuestionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
    this.isFilled = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;

    return TextFieldTapRegion(
      enabled: isFilled && LiquidGlass.isAvailable,
      child: GlassIconButton(
        icon: icon,
        label: label,
        style: isFilled ? GlassStyle.filled : GlassStyle.plain,
        color: isFilled ? (onPressed == null ? null : textOn(accent)) : color,
        onPressed: onPressed,
        fallback: IconButton(
          tooltip: label,
          icon: Icon(icon, color: color),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
