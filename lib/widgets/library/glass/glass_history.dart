import 'package:material_ui/material_ui.dart';

import '../../../screens/library/library_controller.dart';
import '../../settings/common/settings_card.dart';
import 'glass_history_item.dart';

class GlassHistory extends StatelessWidget {
  final LibraryController controller;
  final ValueChanged<Map<String, dynamic>> onItemTap;
  final ValueChanged<String> onSearch;

  const GlassHistory({
    super.key,
    required this.controller,
    required this.onItemTap,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final items = controller.shownItems;
    final round = Radius.circular(SettingsCard.radius);

    return SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => ClipRRect(
        key: ValueKey((items[index]['query'], items[index]['timestamp'])),
        borderRadius: BorderRadius.vertical(
          top: index == 0 ? round : Radius.zero,
          bottom: index == items.length - 1 ? round : Radius.zero,
        ),
        child: GlassHistoryItem(
          item: items[index],
          isLast: index == items.length - 1,
          onTap: () => onItemTap(items[index]),
          onSearch: () => onSearch(items[index]['query'] as String),
          onDeleted: () => controller.deleteItem(items[index]),
        ),
      ),
    );
  }
}
