import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../l10n/l10n.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/library/library_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../widgets/quick_actions/quick_action_host.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const SearchScreen(),
    const LibraryScreen(),
    const SettingsScreen(),
  ];

  void setCurrentIndex(int index) {
    if (index >= 0 && index < _screens.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Home screen widget taps open the search tab, which runs the action.
    return QuickActionHost(
      onAction: (_) => setCurrentIndex(0),
      child: _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    final l10n = context.l10n;
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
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
