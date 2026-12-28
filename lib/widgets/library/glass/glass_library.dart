import 'package:material_ui/material_ui.dart';

import '../../../screens/library/library_controller.dart';
import '../../common/glass/glass_surface.dart';
import '../../common/glass/soft_top_edge.dart';
import '../toolbar/library_search_field.dart';
import 'glass_library_list.dart';
import 'glass_library_toolbar.dart';

class GlassLibrary extends StatefulWidget {
  final LibraryController controller;
  final ValueChanged<Map<String, dynamic>> onItemTap;
  final ValueChanged<String> onSearch;

  const GlassLibrary({
    super.key,
    required this.controller,
    required this.onItemTap,
    required this.onSearch,
  });

  @override
  State<GlassLibrary> createState() => _GlassLibraryState();
}

class _GlassLibraryState extends State<GlassLibrary> {
  bool _isSearching = false;

  void _closeSearch() {
    widget.controller.search('');
    setState(() => _isSearching = false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return Stack(
      children: [
        Positioned.fill(
          child: SoftTopEdge(
            child: GlassLibraryList(
              controller: controller,
              showTitle: !_isSearching,
              onItemTap: widget.onItemTap,
              onSearch: widget.onSearch,
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + GlassLibraryList.topSpace,
          left: 16,
          right: 16,
          child: _isSearching
              ? GlassSurface(
                  fallback: const SizedBox.shrink(),
                  child: LibrarySearchField(
                    onChanged: controller.search,
                    onClosed: _closeSearch,
                  ),
                )
              : GlassLibraryToolbar(
                  controller: controller,
                  onSearch: () => setState(() => _isSearching = true),
                ),
        ),
      ],
    );
  }
}
