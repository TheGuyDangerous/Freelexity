import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class ModelTitle extends StatelessWidget {
  final String name;
  final bool isRecommended;

  const ModelTitle({
    super.key,
    required this.name,
    required this.isRecommended,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Text(name, style: theme.textTheme.titleMedium)),
        if (isRecommended)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              context.l10n.modelsRecommended,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }
}
