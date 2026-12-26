import 'package:material_ui/material_ui.dart';

class SettingsIcon extends StatelessWidget {
  final IconData icon;

  const SettingsIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: theme.colorScheme.primary, size: 20),
    );
  }
}
