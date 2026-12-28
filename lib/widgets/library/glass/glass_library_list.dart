import 'package:material_ui/material_ui.dart';

import '../../../screens/library/library_controller.dart';
import '../empty_state.dart';
import '../incognito_message.dart';
import 'glass_history.dart';
import 'glass_library_title.dart';
import 'library_refresh.dart';

class GlassLibraryList extends StatelessWidget {
  static const double topSpace = 6;

  final LibraryController controller;
  final bool showTitle;
  final ValueChanged<Map<String, dynamic>> onItemTap;
  final ValueChanged<String> onSearch;

  const GlassLibraryList({
    super.key,
    required this.controller,
    required this.showTitle,
    required this.onItemTap,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.paddingOf(context);
    final top = screen.top + topSpace;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          LibraryRefresh(topSpace: top, onRefresh: controller.reload),
          SliverPadding(
            padding: EdgeInsetsDirectional.only(top: top, start: 16, end: 16),
            sliver: SliverToBoxAdapter(
              child: GlassLibraryTitle(isVisible: showTitle),
            ),
          ),
          if (controller.shownItems.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: controller.isIncognito
                  ? const IncognitoMessage()
                  : const EmptyState(),
            )
          else
            SliverPadding(
              padding: EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                bottom: 16 + screen.bottom,
              ),
              sliver: GlassHistory(
                controller: controller,
                onItemTap: onItemTap,
                onSearch: onSearch,
              ),
            ),
        ],
      ),
    );
  }
}
