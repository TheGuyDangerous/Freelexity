import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/models/model_manager_controller.dart';
import '../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../utils/format/byte_format.dart';
import '../common/muted_style.dart';
import '../common/settings_panel.dart';
import 'actions/curated_model_action.dart';
import 'model_descriptions.dart';
import 'model_title.dart';
import 'status/ram_warning.dart';

class CuratedModelCard extends StatelessWidget {
  final CuratedModel model;
  final ModelManagerController controller;

  const CuratedModelCard({
    super.key,
    required this.model,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SettingsPanel(
      key: Key('curated-${model.id}'),
      children: [
        ModelTitle(name: model.name, isRecommended: model.recommended),
        const SizedBox(height: 4),
        Text(
          l10n.modelsDetails(
            model.parameters,
            model.quantization,
            formatBytes(model.sizeBytes, l10n),
            formatBytes(model.ramBytes, l10n),
          ),
          style: mutedStyle(theme, theme.textTheme.bodyMedium),
        ),
        const SizedBox(height: 4),
        Text(
          model.localizedDescription(l10n),
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          l10n.modelsLicense(model.license),
          style: mutedStyle(theme, theme.textTheme.bodySmall),
        ),
        RamWarning(ramBytes: model.ramBytes, controller: controller),
        const SizedBox(height: 8),
        CuratedModelAction(model: model, controller: controller),
      ],
    );
  }
}
