import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class ThreadLoadingAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ThreadLoadingAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Text(
        context.l10n.threadSearching,
        style: theme.textTheme.titleLarge,
      ),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
