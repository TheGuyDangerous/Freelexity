import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'ambiguity_type_look.dart';

class ClarifiedQuery extends StatelessWidget {
  final String ambiguityType;
  final String originalQuery;

  const ClarifiedQuery({
    super.key,
    required this.ambiguityType,
    required this.originalQuery,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ambiguityTypeName(l10n, ambiguityType),
          style: theme.textTheme.bodyMedium!.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.secondary,
          ),
        ),
        if (originalQuery.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            l10n.ambiguityOriginalQuery(originalQuery),
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSecondaryContainer.withValues(
                alpha: 0.7,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
