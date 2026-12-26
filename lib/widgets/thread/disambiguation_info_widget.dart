import 'package:material_ui/material_ui.dart';

import 'ambiguity_type_look.dart';
import 'clarified_query.dart';

class DisambiguationInfoWidget extends StatelessWidget {
  final Map<String, dynamic> disambiguationInfo;

  const DisambiguationInfoWidget({super.key, required this.disambiguationInfo});

  @override
  Widget build(BuildContext context) {
    if (disambiguationInfo['wasDisambiguated'] != true) {
      return const SizedBox.shrink();
    }

    final colors = Theme.of(context).colorScheme;
    final type = disambiguationInfo['ambiguityType'] as String? ?? 'unknown';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.secondary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(ambiguityTypeIcon(type), color: colors.secondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: ClarifiedQuery(
              ambiguityType: type,
              originalQuery:
                  disambiguationInfo['originalQuery'] as String? ?? '',
            ),
          ),
        ],
      ),
    );
  }
}
