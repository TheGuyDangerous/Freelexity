import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/settings/models/model_manager_controller.dart';
import '../../../services/llm/on_device/catalog/model_catalog.dart';
import '../common/muted_style.dart';
import 'actions/import_model_button.dart';
import 'curated_model_card.dart';
import 'imported_model_card.dart';
import 'models_heading.dart';
import 'status/model_status_card.dart';

class ModelList extends StatelessWidget {
  final ModelManagerController controller;

  const ModelList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final importedModels = controller.importedModels;

    return ListView(
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 16) +
          MediaQuery.paddingOf(context),
      children: [
        ModelStatusCard(controller: controller),
        const SizedBox(height: 12),
        Text(
          Platform.isIOS ? l10n.modelsKeepOpenIos : l10n.modelsKeepOpen,
          style: mutedStyle(theme, theme.textTheme.bodySmall),
        ),
        ModelsHeading(l10n.modelsDownloadHeading),
        for (final model in curatedModels) ...[
          CuratedModelCard(model: model, controller: controller),
          const SizedBox(height: 12),
        ],
        ModelsHeading(l10n.modelsOwnHeading),
        if (importedModels.isEmpty)
          Text(
            l10n.modelsImportHint,
            style: mutedStyle(theme, theme.textTheme.bodyMedium),
          ),
        for (final model in importedModels) ...[
          ImportedModelCard(model: model, controller: controller),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        ImportModelButton(controller: controller),
        const SizedBox(height: 24),
      ],
    );
  }
}
