import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/model_manager_view_model.dart';
import '../../../utils/byte_format.dart';
import '../muted_style.dart';
import '../settings_panel.dart';
import 'ram_warning.dart';
import 'stored_model_actions.dart';
import '../../../services/llm/on_device/stored_model.dart';

class ImportedModelCard extends StatelessWidget {
  final StoredModel model;
  final ModelManagerViewModel viewModel;

  const ImportedModelCard({
    super.key,
    required this.model,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SettingsPanel(
      key: Key('imported-${model.fileName}'),
      children: [
        Text(model.fileName, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          l10n.modelsImportedSize(
            formatBytes(model.sizeBytes, l10n),
            formatBytes(model.ramBytes, l10n),
          ),
          style: mutedStyle(theme, theme.textTheme.bodyMedium),
        ),
        RamWarning(ramBytes: model.ramBytes, viewModel: viewModel),
        const SizedBox(height: 8),
        StoredModelActions(model: model, viewModel: viewModel),
      ],
    );
  }
}
