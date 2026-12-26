import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/format/number_formatter.dart';
import 'library_stat_row.dart';

class LibraryStatsSheet extends StatelessWidget {
  final int itemCount;
  final int savedCount;

  const LibraryStatsSheet({
    super.key,
    required this.itemCount,
    required this.savedCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.libraryStatsTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 20),
          LibraryStatRow(
            label: l10n.libraryStatsTotal,
            value: formatNumber(itemCount, l10n),
          ),
          LibraryStatRow(
            label: l10n.libraryStatsSaved,
            value: formatNumber(savedCount, l10n),
          ),
          LibraryStatRow(
            label: l10n.libraryStatsHistory,
            value: formatNumber(itemCount - savedCount, l10n),
          ),
        ],
      ),
    );
  }
}
