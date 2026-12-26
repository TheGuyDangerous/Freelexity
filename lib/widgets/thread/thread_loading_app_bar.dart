import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

class ThreadLoadingAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final bool isSearch;
  final bool isClarifying;

  const ThreadLoadingAppBar({
    super.key,
    required this.isSearch,
    required this.isClarifying,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  String _title(AppLocalizations l10n) {
    if (isClarifying) return l10n.threadClarifyTitle;
    return isSearch ? l10n.threadSearching : l10n.threadLoadingSaved;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Text(_title(context.l10n), style: theme.textTheme.titleLarge),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
