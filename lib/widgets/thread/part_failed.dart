import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../common/glass/glass_button.dart';
import '../common/glass/glass_style.dart';

class PartFailed extends StatelessWidget {
  final String problem;
  final VoidCallback? onRetry;

  const PartFailed({super.key, required this.problem, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          problem,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        GlassButton(
          text: context.l10n.threadTryAgain,
          icon: Iconsax.refresh,
          style: GlassStyle.tinted,
          onPressed: onRetry,
          fallback: FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Iconsax.refresh, size: 18),
            label: Text(context.l10n.threadTryAgain),
          ),
        ),
      ],
    );
  }
}
