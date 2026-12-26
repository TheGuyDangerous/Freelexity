import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/models/model_manager_controller.dart';
import '../../../services/llm/on_device/storage/stored_model.dart';
import '../../../utils/format/byte_format.dart';
import '../common/muted_style.dart';
import '../common/settings_panel.dart';
import 'actions/stored_model_actions.dart';
import 'status/ram_warning.dart';

class ImportedModelCard extends StatelessWidget {
  final StoredModel model;
  final ModelManagerController controller;

  const ImportedModelCard({
    super.key,
    required this.model,
    required this.controller,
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
        RamWarning(ramBytes: model.ramBytes, controller: controller),
        const SizedBox(height: 8),
        StoredModelActions(model: model, controller: controller),
      ],
    );
  }
}
