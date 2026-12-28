import 'package:material_ui/material_ui.dart';

import '../../screens/library/library_controller.dart';
import '../../utils/liquid_glass.dart';
import '../settings/common/settings_theme.dart';
import 'glass/glass_library.dart';
import 'library_content.dart';
import 'toolbar/library_toolbar.dart';

class LibraryLayout extends StatelessWidget {
  final LibraryController controller;
  final ValueChanged<Map<String, dynamic>> onItemTap;
  final ValueChanged<String> onSearch;

  const LibraryLayout({
    super.key,
    required this.controller,
    required this.onItemTap,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    if (LiquidGlass.isAvailable) {
      return SettingsTheme(
        child: Scaffold(
          body: SafeArea(
            top: false,
            bottom: false,
            child: GlassLibrary(
              controller: controller,
              onItemTap: onItemTap,
              onSearch: onSearch,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LibraryToolbar(controller: controller),
            Expanded(
              child: LibraryContent(
                controller: controller,
                onItemTap: onItemTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
