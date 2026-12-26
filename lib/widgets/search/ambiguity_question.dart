import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

class AmbiguityQuestion extends StatelessWidget {
  const AmbiguityQuestion({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Icons.help_outline, color: theme.colorScheme.primary, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            context.l10n.ambiguityQuestion,
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
