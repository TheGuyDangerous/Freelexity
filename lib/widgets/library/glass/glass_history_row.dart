import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/format/date_formatter.dart';
import '../../settings/common/muted_style.dart';
import '../history/history_item_header.dart';
import '../history/history_item_images.dart';

class GlassHistoryRow extends StatelessWidget {
  static const double _textStart = 62;

  final Map<String, dynamic> item;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDelete;

  const GlassHistoryRow({
    super.key,
    required this.item,
    required this.isLast,
    required this.onTap,
    required this.onLongPress,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final time = formatTimestamp(item['timestamp'] as String? ?? '', l10n);

    return MergeSemantics(
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.dialogDelete): onDelete,
        },
        child: Material(
          color: theme.colorScheme.surface,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HistoryItemHeader(item: item),
                HistoryItemImages(
                  images: item['images'],
                  margin: const EdgeInsetsDirectional.fromSTEB(
                    _textStart,
                    4,
                    16,
                    12,
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    _textStart,
                    0,
                    16,
                    14,
                  ),
                  child: Text(
                    time,
                    style: mutedStyle(theme, theme.textTheme.bodySmall),
                  ),
                ),
                if (!isLast) const Divider(height: 0.5, indent: _textStart),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
