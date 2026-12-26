import 'package:material_ui/material_ui.dart';

class LibraryMessageIcon extends StatelessWidget {
  final IconData icon;

  const LibraryMessageIcon({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(60),
      ),
      child: Icon(icon, size: 48, color: theme.colorScheme.primary),
    );
  }
}
