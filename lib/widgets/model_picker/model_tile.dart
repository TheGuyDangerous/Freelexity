import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/answer_model.dart';
import '../../utils/liquid_glass.dart';
import '../settings/common/muted_style.dart';

class ModelTile extends StatelessWidget {
  final AnswerModel model;
  final String? hint;
  final bool isSelected;
  final VoidCallback onTap;

  const ModelTile({
    super.key,
    required this.model,
    this.hint,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListTile(
      key: Key('model-${model.id}'),
      selected: isSelected,
      selectedTileColor: LiquidGlass.isAvailable
          ? null
          : scheme.primary.withValues(alpha: 0.08),
      title: Text(
        model.name,
        style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
      ),
      subtitle: hint == null
          ? null
          : Text(hint!, style: mutedStyle(theme, theme.textTheme.bodySmall)),
      trailing: isSelected
          ? Icon(Iconsax.tick_circle, color: scheme.primary)
          : null,
      onTap: onTap,
    );
  }
}
