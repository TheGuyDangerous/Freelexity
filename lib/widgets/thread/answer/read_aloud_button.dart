import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_icon_button.dart';
import '../../common/glass/glass_style.dart';

class ReadAloudButton extends StatelessWidget {
  final bool isSpeaking;
  final VoidCallback? onPressed;

  const ReadAloudButton({
    super.key,
    required this.isSpeaking,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icon = isSpeaking ? Iconsax.volume_slash : Iconsax.volume_high;

    return GlassIconButton(
      icon: icon,
      label: isSpeaking ? l10n.threadStopReading : l10n.threadReadAloud,
      style: GlassStyle.plain,
      onPressed: onPressed,
      fallback: IconButton(icon: Icon(icon, size: 20), onPressed: onPressed),
    );
  }
}
