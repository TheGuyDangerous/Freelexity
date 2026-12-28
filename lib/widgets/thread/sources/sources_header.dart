import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/liquid_glass.dart';
import 'favicon_stack.dart';

class SourcesHeader extends StatelessWidget {
  static double get height => LiquidGlass.isAvailable ? 60 : 80;

  final List<Map<String, dynamic>> searchResults;
  final int missing;
  final bool isExpanded;

  const SourcesHeader({
    super.key,
    required this.searchResults,
    this.missing = 0,
    required this.isExpanded,
  });

  IconData get _upArrow =>
      LiquidGlass.isAvailable ? Iconsax.arrow_up_2 : Icons.arrow_drop_up;

  IconData get _downArrow =>
      LiquidGlass.isAvailable ? Iconsax.arrow_down_1 : Icons.arrow_drop_down;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: height,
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
            isExpanded ? _upArrow : _downArrow,
            size: LiquidGlass.isAvailable ? 18 : null,
            color: theme.colorScheme.onSurface,
          ),
        ],
      ),
    );
  }
}
