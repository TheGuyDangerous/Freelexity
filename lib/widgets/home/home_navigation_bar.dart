import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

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
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTabSelected,
      destinations: [
        NavigationDestination(
          icon: const Icon(Iconsax.search_normal),
          label: context.l10n.navSearch,
        ),
        NavigationDestination(
          icon: const Icon(Iconsax.book_1),
          label: context.l10n.navLibrary,
        ),
        NavigationDestination(
          icon: const Icon(Iconsax.setting_2),
          label: context.l10n.navSettings,
        ),
      ],
    );
  }
}
