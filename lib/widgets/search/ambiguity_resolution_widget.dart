import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/disambiguation_option_model.dart';
import '../../models/ambiguity_detection_model.dart';
import 'ambiguity_option_tile.dart';
import 'ambiguity_question.dart';
import 'continue_original_tile.dart';

class AmbiguityResolutionWidget extends StatelessWidget {
  final AmbiguityDetectionResult ambiguityResult;
  final List<DisambiguationOption> options;
  final ValueChanged<DisambiguationOption> onOptionSelected;
  final VoidCallback onContinueWithOriginal;

  const AmbiguityResolutionWidget({
    super.key,
    required this.ambiguityResult,
    required this.options,
    required this.onOptionSelected,
    required this.onContinueWithOriginal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AmbiguityQuestion(),
          const SizedBox(height: 16),
          Text(
            context.l10n.ambiguityDidYouMean,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          for (final option in options)
            AmbiguityOptionTile(
              option: option,
              onTap: () => onOptionSelected(option),
            ),
          const SizedBox(height: 16),
          ContinueOriginalTile(onTap: onContinueWithOriginal),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
