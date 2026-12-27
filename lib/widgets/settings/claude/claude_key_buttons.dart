import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/claude_key_controller.dart';
import '../../../services/llm/claude/claude_key.dart';
import '../../../utils/liquid_glass.dart';
import '../../common/glass/glass_button.dart';
import '../../common/glass/glass_symbols.dart';
import 'check_key_button.dart';

class ClaudeKeyButtons extends StatelessWidget {
  final ClaudeKeyController controller;

  const ClaudeKeyButtons({super.key, required this.controller});

  void _openKeysPage() =>
      launchUrl(claudeKeysPage, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canCheck =
        !controller.isChecking &&
        (controller.hasKey || controller.field.text.trim().isNotEmpty);

    return Wrap(
      spacing: 8,
      runSpacing: LiquidGlass.isAvailable ? 8 : 0,
      children: [
        CheckKeyButton(
          isChecking: controller.isChecking,
          onPressed: canCheck ? controller.check : null,
        ),
        if (controller.hasKey)
          GlassButton(
            text: l10n.claudeKeyRemove,
            symbol: GlassSymbols.delete,
            isDestructive: true,
            onPressed: controller.isChecking ? null : controller.remove,
            fallback: TextButton.icon(
              onPressed: controller.isChecking ? null : controller.remove,
              icon: const Icon(Iconsax.trash, size: 18),
              label: Text(l10n.claudeKeyRemove),
            ),
          )
        else
          GlassButton(
            text: l10n.claudeKeyGet,
            symbol: GlassSymbols.openPage,
            onPressed: _openKeysPage,
            fallback: TextButton.icon(
              onPressed: _openKeysPage,
              icon: const Icon(Iconsax.export_1, size: 18),
              label: Text(l10n.claudeKeyGet),
            ),
          ),
      ],
    );
  }
}
