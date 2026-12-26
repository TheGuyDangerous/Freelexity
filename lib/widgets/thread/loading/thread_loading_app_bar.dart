import 'package:material_ui/material_ui.dart';

class ThreadLoadingAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;

  const ThreadLoadingAppBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Text(title, style: theme.textTheme.titleLarge),
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
