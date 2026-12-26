import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';

import '../../utils/constants.dart';

class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Called with the place of the share button on screen.
  final ValueChanged<Rect> onSharePressed;

  const SearchAppBar({super.key, required this.onSharePressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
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
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Iconsax.export),
            onPressed: () {
              final button = context.findRenderObject()! as RenderBox;
              onSharePressed(button.localToGlobal(Offset.zero) & button.size);
            },
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
