import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/claude_key_controller.dart';
import '../../../services/llm/claude/claude_key.dart';

class ClaudeKeyButtons extends StatelessWidget {
  final ClaudeKeyController controller;

  const ClaudeKeyButtons({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canCheck =
        !controller.isChecking &&
        (controller.hasKey || controller.field.text.trim().isNotEmpty);

    return Wrap(
      spacing: 8,
      children: [
        FilledButton.tonalIcon(
          onPressed: canCheck ? controller.check : null,
          icon: controller.isChecking
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Iconsax.tick_circle, size: 18),
          label: Text(l10n.claudeKeyCheck),
        ),
        if (controller.hasKey)
          TextButton.icon(
            onPressed: controller.isChecking ? null : controller.remove,
            icon: const Icon(Iconsax.trash, size: 18),
            label: Text(l10n.claudeKeyRemove),
          )
        else
          TextButton.icon(
            onPressed: () =>
                launchUrl(claudeKeysPage, mode: LaunchMode.externalApplication),
            icon: const Icon(Iconsax.export_1, size: 18),
            label: Text(l10n.claudeKeyGet),
          ),
      ],
    );
  }
}
