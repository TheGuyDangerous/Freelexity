import 'package:freelexity/widgets/common/glass/glass_button.dart';
import 'package:freelexity/widgets/common/glass/glass_icon_button.dart';
import 'package:freelexity/widgets/common/glass/glass_menu_button.dart';
import 'package:freelexity/widgets/common/glass/glass_menu_item.dart';
import 'package:freelexity/widgets/common/glass/glass_symbols.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

class PartsBar extends StatelessWidget {
  const PartsBar({super.key});

  @override
  Widget build(BuildContext context) {
    const nothing = SizedBox.shrink();

    return Row(
      children: [
        GlassIconButton(
          symbol: GlassSymbols.close,
          label: 'Close',
          onPressed: () => Navigator.of(context).pop(),
          fallback: nothing,
        ),
        const Spacer(),
        GlassButton(text: 'Skip', onPressed: () {}, fallback: nothing),
        const SizedBox(width: 12),
        GlassMenuButton<int>(
          icon: Iconsax.camera,
          label: 'Photo search',
          items: const [
            GlassMenuItem(
              value: 0,
              title: 'Take a photo',
              icon: Iconsax.camera,
            ),
            GlassMenuItem(
              value: 1,
              title: 'Choose a photo',
              icon: Iconsax.gallery,
            ),
          ],
          onSelected: (_) {},
          fallback: nothing,
        ),
      ],
    );
  }
}
