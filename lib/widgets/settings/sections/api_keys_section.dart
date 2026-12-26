import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../claude/claude_key_card.dart';
import '../common/settings_section.dart';

class ApiKeysSection extends StatelessWidget {
  const ApiKeysSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: context.l10n.settingsApiKeysSection,
      icon: Iconsax.key,
      children: const [ClaudeKeyCard()],
    );
  }
}
