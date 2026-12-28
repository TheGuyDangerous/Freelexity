import 'package:material_ui/material_ui.dart';

import '../../utils/constants.dart';
import '../../utils/liquid_glass.dart';
import '../common/glass/glass_icon_button.dart';
import 'share_app_button.dart';

class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final ValueChanged<Rect> onSharePressed;

  const SearchAppBar({super.key, required this.onSharePressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final isGlass = LiquidGlass.isAvailable;

    return AppBar(
      backgroundColor: isGlass ? surface.withValues(alpha: 0) : surface,
      actionsPadding: GlassIconButton.barPadding,
      elevation: 0,
      centerTitle: true,
      title: Text(
        AppConstants.appName,
        style: theme.textTheme.headlineMedium?.copyWith(
          fontFamily: 'Raleway',
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        ShareAppButton(onPressed: onSharePressed),
        if (!isGlass) const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
