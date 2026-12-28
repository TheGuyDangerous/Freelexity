import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../common/glass/glass_tab.dart';
import '../common/glass/glass_tabs.dart';

class HomeNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const HomeNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return GlassTabs(
      tabs: [
        GlassTab(
          title: l10n.navSearch,
          icon: Iconsax.search_normal,
          selectedIcon: Iconsax.search_normal5,
        ),
        GlassTab(
          title: l10n.navLibrary,
          icon: Iconsax.book_1,
          selectedIcon: Iconsax.book_15,
        ),
        GlassTab(
          title: l10n.navSettings,
          icon: Iconsax.setting_2,
          selectedIcon: Iconsax.setting_25,
        ),
      ],
      selected: currentIndex,
      onChanged: onTabSelected,
      fallback: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTabSelected,
        destinations: [
          NavigationDestination(
            icon: const Icon(Iconsax.search_normal),
            label: l10n.navSearch,
          ),
          NavigationDestination(
            icon: const Icon(Iconsax.book_1),
            label: l10n.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Iconsax.setting_2),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
