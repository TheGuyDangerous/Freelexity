import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../theme/theme_provider.dart';

class OfflineLabel extends StatelessWidget {
  const OfflineLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode
            ? const Color.fromRGBO(28, 36, 31, 1)
            : const Color.fromRGBO(245, 245, 220, 1),
        border: Border.all(
          color: themeProvider.isDarkMode
              ? const Color.fromRGBO(70, 92, 30, 1)
              : const Color.fromRGBO(192, 192, 168, 1),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        context.l10n.libraryOffline,
        style: TextStyle(
          color: themeProvider.isDarkMode
              ? const Color.fromRGBO(168, 221, 32, 1)
              : const Color.fromRGBO(28, 36, 31, 1),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
