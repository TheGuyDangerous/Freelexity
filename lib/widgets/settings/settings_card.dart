import 'package:material_ui/material_ui.dart';

class SettingsCard extends StatelessWidget {
  final Widget child;
  final bool isSelected;

  const SettingsCard({super.key, required this.child, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isSelected
            ? BorderSide(color: theme.colorScheme.primary, width: 2)
            : BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
