import 'package:material_ui/material_ui.dart';

class AssistantChoiceTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const AssistantChoiceTitle({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
      ],
    );
  }
}
