import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

class DisambiguationInfoWidget extends StatelessWidget {
  final Map<String, dynamic> disambiguationInfo;

  const DisambiguationInfoWidget({
    super.key,
    required this.disambiguationInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    // Skip if not disambiguated
    if (!disambiguationInfo.containsKey('wasDisambiguated') ||
        disambiguationInfo['wasDisambiguated'] != true) {
      return const SizedBox.shrink();
    }

    final String originalQuery =
        disambiguationInfo['originalQuery'] as String? ?? '';
    final String ambiguityType =
        disambiguationInfo['ambiguityType'] as String? ?? 'unknown';

    String ambiguityTypeDisplay = '';
    IconData ambiguityIcon = Icons.help_outline;

    switch (ambiguityType) {
      case 'named_entity':
        ambiguityTypeDisplay = l10n.ambiguityTypeNamedEntity;
        ambiguityIcon = Icons.person_outline;
        break;
      case 'terminology':
        ambiguityTypeDisplay = l10n.ambiguityTypeTerminology;
        ambiguityIcon = Icons.text_fields;
        break;
      case 'acronym':
        ambiguityTypeDisplay = l10n.ambiguityTypeAcronym;
        ambiguityIcon = Icons.short_text;
        break;
      case 'homonym':
        ambiguityTypeDisplay = l10n.ambiguityTypeHomonym;
        ambiguityIcon = Icons.double_arrow;
        break;
      case 'missing_context':
        ambiguityTypeDisplay = l10n.ambiguityTypeMissingContext;
        ambiguityIcon = Icons.visibility_off;
        break;
      default:
        ambiguityTypeDisplay = l10n.ambiguityTypeOther;
        ambiguityIcon = Icons.help_outline;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.secondary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            ambiguityIcon,
            color: theme.colorScheme.secondary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ambiguityTypeDisplay,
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
                      color: theme.colorScheme.onSecondaryContainer
                          .withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
