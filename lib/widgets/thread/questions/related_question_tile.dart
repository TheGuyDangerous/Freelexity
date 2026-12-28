import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';

class RelatedQuestionTile extends StatelessWidget {
  final String question;
  final VoidCallback? onTap;

  const RelatedQuestionTile({
    super.key,
    required this.question,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isGlass = LiquidGlass.isAvailable;

    return ListTile(
      title: Text(
        question,
        style: isGlass
            ? theme.textTheme.titleMedium
            : theme.textTheme.bodyMedium,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(
        Iconsax.arrow_right_3,
        color: theme.colorScheme.onSurface.withValues(
          alpha: onTap == null ? 0.2 : 0.7,
        ),
        size: 18,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isGlass ? 0 : 8,
      ),
      dense: true,
      onTap: onTap,
    );
  }
}
