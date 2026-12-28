import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart';

import '../../../theme/readable_accent.dart';
import '../../common/glass/glass_icon_button.dart';
import '../../common/glass/glass_style.dart';

class SearchBarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isFilled;
  final VoidCallback onPressed;

  const SearchBarButton({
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

    return GlassIconButton(
      icon: icon,
      label: label,
      style: isFilled ? GlassStyle.filled : GlassStyle.plain,
      color: isFilled ? textOn(accent) : color,
      onPressed: onPressed,
      fallback: IconButton(
        tooltip: label,
        icon: Icon(icon, color: color),
        onPressed: onPressed,
      ),
    );
  }
}
