import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class ThreadLoadingAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final bool isSearch;

  const ThreadLoadingAppBar({super.key, required this.isSearch});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Text(
        isSearch ? l10n.threadSearching : l10n.threadLoadingSaved,
        style: theme.textTheme.titleLarge,
      ),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
