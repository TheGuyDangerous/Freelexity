import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../settings/common/muted_style.dart';

class ModelSheetTitle extends StatelessWidget {
  final bool isChosen;

  const ModelSheetTitle({super.key, required this.isChosen});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.modelSheetTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isChosen ? l10n.modelSheetHint : l10n.modelSheetFirstHint,
            style: mutedStyle(theme, theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
