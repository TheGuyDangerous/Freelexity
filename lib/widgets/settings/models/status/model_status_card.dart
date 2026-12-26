import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_view_model.dart';
import '../../common/muted_style.dart';
import '../../common/settings_panel.dart';
import 'model_status_rows.dart';
import '../../../../services/llm/on_device/model_loader.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';

class ModelStatusCard extends StatelessWidget {
  final ModelManagerViewModel viewModel;

  const ModelStatusCard({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SettingsPanel(
      children: [
        ModelStatusRows(viewModel: viewModel),
        if (viewModel.loadState == ModelLoadState.loading)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
        if (viewModel.loadState == ModelLoadState.loaded)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: const Key('unload'),
              onPressed: viewModel.isGenerating ? null : viewModel.unload,
              icon: const Icon(Iconsax.stop, size: 18),
              label: Text(l10n.modelsUnload),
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
