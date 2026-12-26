import 'package:material_ui/material_ui.dart';

import '../../screens/library/library_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/settings/settings_screen.dart';

class HomeTabs extends StatelessWidget {
  static const int search = 0;
  static const int library = 1;
  static const int settings = 2;

  final int currentIndex;
  final bool settingsOpened;

  const HomeTabs({
    super.key,
    required this.currentIndex,
    required this.settingsOpened,
  });

  @override
  Widget build(BuildContext context) {
    const notOpened = SizedBox.shrink();
    final tabs = [
      SearchScreen(isShown: currentIndex == search),
      currentIndex == library ? const LibraryScreen() : notOpened,
      settingsOpened ? const SettingsScreen() : notOpened,
    ];

    return IndexedStack(
      index: currentIndex,
      children: [
        for (final (index, tab) in tabs.indexed)
          TickerMode(enabled: index == currentIndex, child: tab),
      ],
    );
  }
}
