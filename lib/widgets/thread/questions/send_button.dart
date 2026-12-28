import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'glass_send_button.dart';

class SendButton extends StatelessWidget {
  final bool isAnswering;
  final bool hasText;
  final VoidCallback onPressed;

  const SendButton({
    super.key,
    required this.isAnswering,
    required this.hasText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (LiquidGlass.isAvailable) {
      return GlassSendButton(
        isAnswering: isAnswering,
        onPressed: hasText ? onPressed : null,
      );
    }
    if (isAnswering) {
      return const SizedBox.square(
        dimension: 48,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return IconButton(
      icon: Icon(Iconsax.send_1, color: Theme.of(context).colorScheme.primary),
      onPressed: onPressed,
    );
  }
}
