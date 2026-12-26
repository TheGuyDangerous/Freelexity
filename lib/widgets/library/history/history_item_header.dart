import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../offline_label.dart';
import 'history_item_icon.dart';

class HistoryItemHeader extends StatelessWidget {
  final Map<String, dynamic> item;

  const HistoryItemHeader({super.key, required this.item});

  String _shorten(String text) =>
      text.length > 100 ? '${text.substring(0, 100)}...' : text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isSaved = item['isSaved'] == true;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HistoryItemIcon(isSaved: isSaved),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['query'] as String? ?? l10n.libraryNoQuery,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isSaved) const OfflineLabel(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _shorten(item['summary'] as String? ?? l10n.libraryNoSummary),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
