import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/library/library_controller.dart';
import 'library_search_field.dart';
import 'library_stats_sheet.dart';
import 'library_title.dart';

class LibraryToolbar extends StatefulWidget {
  final LibraryController controller;

  const LibraryToolbar({super.key, required this.controller});

  @override
  State<LibraryToolbar> createState() => _LibraryToolbarState();
}

class _LibraryToolbarState extends State<LibraryToolbar> {
  bool _showSearch = false;

  void _closeSearch() {
    widget.controller.search('');
    setState(() => _showSearch = false);
  }

  void _showStats() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => LibraryStatsSheet(
        itemCount: widget.controller.itemCount,
        savedCount: widget.controller.savedCount,
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (_showSearch)
            Expanded(
              child: LibrarySearchField(
                onChanged: widget.controller.search,
                onClosed: _closeSearch,
              ),
            )
          else ...[
            const Expanded(child: LibraryTitle()),
            IconButton(icon: const Icon(Iconsax.chart), onPressed: _showStats),
            IconButton(
              icon: const Icon(Iconsax.search_normal),
              onPressed: () => setState(() => _showSearch = true),
            ),
            IconButton(
              icon: const Icon(Iconsax.export_1),
              onPressed: () => _showMessage(l10n.libraryExportSoon),
            ),
          ],
          IconButton(
            icon: const Icon(Iconsax.filter),
            onPressed: () => _showMessage(l10n.libraryFilterSoon),
          ),
        ],
      ),
    );
  }
}
