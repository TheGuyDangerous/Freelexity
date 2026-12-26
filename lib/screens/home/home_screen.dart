import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';

import '../../l10n/l10n.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/library/library_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../widgets/assistant/assistant_answer_receiver.dart';
import '../../widgets/quick_actions/quick_action_host.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  static const int _searchTab = 0;
  static const int _libraryTab = 1;
  static const int _settingsTab = 2;

  int _currentIndex = _searchTab;
  bool _settingsOpened = false;

  void setCurrentIndex(int index) {
    if (index >= _searchTab && index <= _settingsTab) {
      setState(() {
        _currentIndex = index;
        if (index == _settingsTab) _settingsOpened = true;
      });
    }
  }

  /// Search and settings stay alive behind the other tabs, so what was typed
  /// there is not lost. The library has nothing to lose and is built anew
  /// every time, which loads the latest searches.
  Widget _buildTabs() {
    final tabs = [
      SearchScreen(isShown: _currentIndex == _searchTab),
      if (_currentIndex == _libraryTab)
        const LibraryScreen()
      else
        const SizedBox.shrink(),
      if (_settingsOpened) const SettingsScreen() else const SizedBox.shrink(),
    ];
    return IndexedStack(
      index: _currentIndex,
      children: [
        for (final (index, tab) in tabs.indexed)
          TickerMode(enabled: index == _currentIndex, child: tab),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Home screen widget taps open the search tab, which runs the action.
    // "Open in app" on the assistant overlay opens its answer here.
    return AssistantAnswerReceiver(
      child: QuickActionHost(
        onAction: (_) => setCurrentIndex(0),
        child: _buildScaffold(),
      ),
    );
  }

  Widget _buildScaffold() {
    final l10n = context.l10n;
    return Scaffold(
      body: _buildTabs(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: setCurrentIndex,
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
