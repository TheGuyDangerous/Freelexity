import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/liquid_glass.dart';
import '../common/glass/glass_icon_button.dart';

class ShareAppButton extends StatelessWidget {
  final ValueChanged<Rect> onPressed;

  const ShareAppButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    void share() {
      final button = context.findRenderObject()! as RenderBox;
      onPressed(button.localToGlobal(Offset.zero) & button.size);
    }

    final fallback = IconButton(
      icon: const Icon(Iconsax.export),
      onPressed: share,
    );
    if (!LiquidGlass.isAvailable) return fallback;

    return GlassIconButton(
      icon: Iconsax.export,
      label: context.l10n.shareApp,
      onPressed: share,
      fallback: fallback,
    );
  }
}
