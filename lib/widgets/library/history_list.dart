import 'package:material_ui/material_ui.dart';

import 'history/clear_history_button.dart';
import 'history/history_item.dart';

class HistoryList extends StatelessWidget {
  final List<Map<String, dynamic>> searchHistory;
  final ValueChanged<int> onDeleteItem;
  final VoidCallback onClearAll;
  final ValueChanged<Map<String, dynamic>> onItemTap;

  const HistoryList({
    super.key,
    required this.searchHistory,
    required this.onDeleteItem,
    required this.onClearAll,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClearHistoryButton(onPressed: onClearAll),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
            ),
            itemCount: searchHistory.length,
            itemBuilder: (context, index) => HistoryItem(
              item: searchHistory[index],
              onTap: () => onItemTap(searchHistory[index]),
              onDelete: () => onDeleteItem(index),
            ),
          ),
        ),
      ],
    );
  }
}
