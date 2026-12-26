import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../theme/theme_provider.dart';

class ImagePlaceholder extends StatelessWidget {
  final Widget? child;

  const ImagePlaceholder({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return Container(
      color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
      child: Center(
        child:
            child ??
            Icon(
              Iconsax.image,
              color: isDarkMode ? Colors.white70 : Colors.black54,
              size: 40,
            ),
      ),
    );
  }
}
