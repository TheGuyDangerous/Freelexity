import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class ContinueAnswerButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ContinueAnswerButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Iconsax.edit_2, size: 18),
        label: Text(context.l10n.threadContinueAnswer),
      ),
    );
  }
}
