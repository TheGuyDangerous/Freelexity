import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/model_manager_view_model.dart';
import '../../../services/llm/on_device/model_catalog.dart';
import '../../../utils/byte_format.dart';
import '../muted_style.dart';
import '../settings_panel.dart';
import 'curated_model_action.dart';
import 'model_descriptions.dart';
import 'model_title.dart';
import 'ram_warning.dart';

class CuratedModelCard extends StatelessWidget {
  final CuratedModel model;
  final ModelManagerViewModel viewModel;

  const CuratedModelCard({
    super.key,
    required this.model,
    required this.viewModel,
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
        RamWarning(ramBytes: model.ramBytes, viewModel: viewModel),
        const SizedBox(height: 8),
        CuratedModelAction(model: model, viewModel: viewModel),
      ],
    );
  }
}
