import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_button.dart';
import '../../common/glass/glass_style.dart';
import '../../common/glass/glass_symbols.dart';

class CheckKeyButton extends StatelessWidget {
  final bool isChecking;
  final VoidCallback? onPressed;

  const CheckKeyButton({
    super.key,
    required this.isChecking,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.claudeKeyCheck;

    return GlassButton(
      text: text,
      symbol: GlassSymbols.check,
      style: GlassStyle.prominent,
      isBusy: isChecking,
      onPressed: onPressed,
      fallback: FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: isChecking
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Iconsax.tick_circle, size: 18),
        label: Text(text),
      ),
    );
  }
}
