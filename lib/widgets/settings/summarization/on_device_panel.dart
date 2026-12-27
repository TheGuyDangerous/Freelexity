import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/llm/on_device/storage/stored_model.dart';
import '../../../utils/format/byte_format.dart';
import '../../common/glass/glass_button.dart';
import '../../common/glass/glass_style.dart';
import '../../common/glass/glass_symbols.dart';
import '../common/muted_style.dart';
import '../common/panel_card.dart';
import 'summarization_panel.dart';

class OnDevicePanel extends StatelessWidget {
  final StoredModel? model;
  final String? selectedFile;
  final VoidCallback onManageModels;

  const OnDevicePanel({
    super.key,
    required this.model,
    required this.selectedFile,
    required this.onManageModels,
  });

  bool get _isModelMissing => model == null && selectedFile != null;

  String _title(AppLocalizations l10n) {
    if (_isModelMissing) return l10n.summarizationModelMissing;
    return model?.displayName ?? l10n.summarizationNoModel;
  }

  String _description(AppLocalizations l10n) {
    final model = this.model;
    if (_isModelMissing) return l10n.summarizationModelMissingHint;
    if (model == null) return l10n.summarizationNoModelHint;
    return l10n.summarizationModelSize(
      formatBytes(model.sizeBytes, l10n),
      formatBytes(model.ramBytes, l10n),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SummarizationPanel(
      title: l10n.summarizationOnDeviceTitle,
      children: [
        PanelCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _title(l10n),
                key: const Key('on-device-model'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                _description(l10n),
                style: mutedStyle(theme, theme.textTheme.bodyMedium),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassButton(
          text: l10n.summarizationManageModels,
          symbol: GlassSymbols.model,
          style: GlassStyle.prominent,
          onPressed: onManageModels,
          fallback: FilledButton.icon(
            key: const Key('manage-models'),
            onPressed: onManageModels,
            icon: const Icon(Iconsax.cpu, size: 18),
            label: Text(l10n.summarizationManageModels),
          ),
        ),
      ],
    );
  }
}
