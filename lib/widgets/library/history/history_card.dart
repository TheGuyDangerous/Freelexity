import 'package:material_ui/material_ui.dart';

import 'history_item_footer.dart';
import 'history_item_header.dart';
import 'history_item_images.dart';

class HistoryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onDelete;

  const HistoryCard({super.key, required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HistoryItemHeader(item: item),
          HistoryItemImages(images: item['images']),
          HistoryItemFooter(item: item, onDelete: onDelete),
        ],
      ),
    );
  }
}
