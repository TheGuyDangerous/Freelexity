import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../common/settings_section.dart';
import '../summarization/summarization_settings_tile.dart';

class SummarizationSection extends StatelessWidget {
  const SummarizationSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: context.l10n.settingsSummarizationSection,
      icon: Iconsax.cpu,
      children: const [SummarizationSettingsTile()],
    );
  }
}
