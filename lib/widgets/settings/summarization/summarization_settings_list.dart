import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/summarization/local_server_form.dart';
import '../../../screens/settings/summarization/summarization_settings_controller.dart';
import '../../../services/llm/llm_settings.dart';
import '../claude/claude_key_card.dart';
import '../common/muted_style.dart';
import '../common/settings_group.dart';
import 'local_server/local_server_panel.dart';
import 'on_device_panel.dart';
import 'on_device_unsupported.dart';
import 'summarization_panel.dart';
import 'summarization_provider_option.dart';

class SummarizationSettingsList extends StatelessWidget {
  final SummarizationSettingsController controller;
  final LocalServerForm serverForm;
  final VoidCallback onTestConnection;
  final VoidCallback onManageModels;

  const SummarizationSettingsList({
    super.key,
    required this.controller,
    required this.serverForm,
    required this.onTestConnection,
    required this.onManageModels,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = controller.settings.provider;

    return ListView(
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 16) +
          MediaQuery.paddingOf(context),
      children: [
        Text(
          context.l10n.summarizationIntro,
          style: mutedStyle(theme, theme.textTheme.bodyMedium),
        ),
        const SizedBox(height: 16),
        SettingsGroup(
          spacing: 12,
          children: [
            for (final type in SummarizationProviderType.values)
              SummarizationProviderOption(
                type: type,
                isSelected: type == provider,
                onTap: () => controller.setProvider(type),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (provider == SummarizationProviderType.claude)
          SummarizationPanel(
            title: context.l10n.claudeKeyLabel,
            children: const [ClaudeKeyCard()],
          ),
        if (provider == SummarizationProviderType.localServer)
          LocalServerPanel(
            controller: controller,
            form: serverForm,
            onTestConnection: onTestConnection,
          ),
        if (provider == SummarizationProviderType.onDevice)
          controller.onDeviceSupported
              ? OnDevicePanel(
                  model: controller.onDeviceModel,
                  selectedFile: controller.settings.onDeviceModelFile,
                  onManageModels: onManageModels,
                )
              : const OnDeviceUnsupported(),
      ],
    );
  }
}
