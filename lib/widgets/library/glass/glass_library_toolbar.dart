import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/library/library_controller.dart';
import '../../common/glass/glass_bar_button.dart';
import '../../common/glass/glass_button_bar.dart';
import '../../common/glass/glass_menu_item.dart';
import 'confirm_removal.dart';
import 'show_library_stats.dart';

class GlassLibraryToolbar extends StatelessWidget {
  final LibraryController controller;
  final VoidCallback onSearch;

  const GlassLibraryToolbar({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  Future<void> _clear(BuildContext context) async {
    final l10n = context.l10n;
    final isConfirmed = await confirmRemoval(
      context,
      title: l10n.libraryClearTitle,
      text: l10n.libraryClearBody,
      action: l10n.dialogDelete,
    );
    if (isConfirmed) await controller.clear();
  }

  List<GlassMenuItem<VoidCallback>> _menu(BuildContext context) {
    final l10n = context.l10n;
    void say(String message) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));

    return [
      GlassMenuItem(
        value: () => showLibraryStats(context, controller),
        title: l10n.libraryStatsTitle,
        icon: Iconsax.chart,
      ),
      GlassMenuItem(
        value: () => say(l10n.libraryFilterSoon),
        title: l10n.libraryFilter,
        icon: Iconsax.filter,
      ),
      GlassMenuItem(
        value: () => say(l10n.libraryExportSoon),
        title: l10n.libraryExport,
        icon: Iconsax.export_1,
      ),
      if (controller.itemCount > 0)
        GlassMenuItem(
          value: () => _clear(context),
          title: l10n.libraryClearAll,
          icon: Iconsax.trash,
          isDestructive: true,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => GlassButtonBar(
          buttons: [
            GlassBarButton(
              icon: Iconsax.search_normal,
              label: l10n.librarySearch,
              onPressed: onSearch,
            ),
            GlassBarButton(
              icon: Iconsax.more,
              label: l10n.libraryMore,
              menu: _menu(context),
            ),
          ],
        ),
      ),
    );
  }
}
