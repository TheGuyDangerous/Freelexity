import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../common/glass/glass_button.dart';
import '../../../common/glass/glass_style.dart';
import '../../../common/glass/glass_symbols.dart';

class ConnectionTestButton extends StatelessWidget {
  final bool isTesting;
  final VoidCallback onPressed;

  const ConnectionTestButton({
    super.key,
    required this.isTesting,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GlassButton(
      text: context.l10n.summarizationTestConnection,
      symbol: GlassSymbols.network,
      style: GlassStyle.prominent,
      isBusy: isTesting,
      onPressed: isTesting ? null : onPressed,
      fallback: FilledButton.icon(
        key: const Key('test-connection'),
        onPressed: isTesting ? null : onPressed,
        icon: isTesting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Iconsax.wifi, size: 18),
        label: Text(context.l10n.summarizationTestConnection),
      ),
    );
  }
}
