import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'favicon_stack.dart';

class SourcesHeader extends StatelessWidget {
  final List<Map<String, dynamic>> searchResults;
  final int missing;
  final bool isExpanded;

  const SourcesHeader({
    super.key,
    required this.searchResults,
    this.missing = 0,
    required this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(Iconsax.document, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.threadSources,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          FaviconStack(searchResults: searchResults, missing: missing),
          const SizedBox(width: 8),
          Icon(
            isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
            color: theme.colorScheme.onSurface,
          ),
        ],
      ),
    );
  }
}
