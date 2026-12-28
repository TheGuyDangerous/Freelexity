import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';
import '../../../../services/llm/on_device/model_loader.dart';
import '../../../common/glass/glass_button.dart';
import '../../../common/glass/glass_progress.dart';
import '../../common/muted_style.dart';
import '../../common/settings_panel.dart';
import 'model_status_rows.dart';

class ModelStatusCard extends StatelessWidget {
  final ModelManagerController controller;

  const ModelStatusCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SettingsPanel(
      children: [
        ModelStatusRows(controller: controller),
        if (controller.loadState == ModelLoadState.loading)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: GlassProgress(
              value: null,
              fallback: LinearProgressIndicator(),
            ),
          ),
        if (controller.loadState == ModelLoadState.loaded)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: GlassButton(
              text: l10n.modelsUnload,
              onPressed: controller.isGenerating ? null : controller.unload,
              fallback: TextButton.icon(
                key: const Key('unload'),
                onPressed: controller.isGenerating ? null : controller.unload,
                icon: const Icon(Iconsax.stop, size: 18),
                label: Text(l10n.modelsUnload),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          l10n.modelsLoadingNote,
          style: mutedStyle(theme, theme.textTheme.bodySmall),
        ),
      ],
    );
  }
}
