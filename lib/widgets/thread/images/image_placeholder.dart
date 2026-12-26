import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.onSurface.withValues(alpha: 0.08),
      child: Center(
        child: Icon(
          Iconsax.image,
          color: colors.onSurface.withValues(alpha: 0.4),
          size: 28,
        ),
      ),
    );
  }
}
