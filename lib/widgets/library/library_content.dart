import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../screens/library/library_controller.dart';
import 'empty_state.dart';
import 'history_list.dart';
import 'incognito_message.dart';

class LibraryContent extends StatefulWidget {
  final LibraryController controller;
  final ValueChanged<Map<String, dynamic>> onItemTap;

  const LibraryContent({
    super.key,
    required this.controller,
    required this.onItemTap,
  });

  @override
  State<LibraryContent> createState() => _LibraryContentState();
}

class _LibraryContentState extends State<LibraryContent> {
  final RefreshController _refreshController = RefreshController();

  Future<void> _refresh() async {
    await widget.controller.load();
    if (mounted) _refreshController.refreshCompleted();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => SmartRefresher(
        controller: _refreshController,
        header: defaultTargetPlatform == TargetPlatform.iOS
            ? null
            : MaterialClassicHeader(
                color: theme.primaryColor,
                semanticsLabel: MaterialLocalizations.of(context)
                    .refreshIndicatorSemanticLabel,
              ),
        onRefresh: _refresh,
        child: controller.shownItems.isEmpty
            ? CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: controller.isIncognito
                        ? const IncognitoMessage()
                        : const EmptyState(),
                  ),
                ],
              )
            : HistoryList(
                searchHistory: controller.shownItems,
                onDeleteItem: controller.delete,
                onClearAll: controller.clear,
                onItemTap: widget.onItemTap,
              ),
      ),
    );
  }
}
