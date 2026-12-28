import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/answer_model.dart';
import '../../services/llm/llm_settings.dart';
import '../common/glass/glass_dividers.dart';
import '../settings/common/settings_card.dart';
import '../settings/summarization/summarization_provider_labels.dart';
import 'claude_model_list.dart';
import 'model_group_title.dart';
import 'model_setup_tile.dart';
import 'model_tile.dart';

class ModelGroup extends StatelessWidget {
  final SummarizationProviderType provider;
  final List<AnswerModel> models;
  final AnswerModel? selected;
  final ValueChanged<AnswerModel> onSelected;

  const ModelGroup({
    super.key,
    required this.provider,
    required this.models,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isClaude = provider == SummarizationProviderType.claude;

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModelGroupTitle(
            icon: provider.icon,
            title: provider.label(context.l10n),
          ),
          SettingsCard(
            child: GlassDividers(
              children: [
                if (models.isEmpty)
                  ModelSetupTile(provider: provider)
                else if (isClaude)
                  ClaudeModelList(
                    models: models,
                    selected: selected,
                    onSelected: onSelected,
                  )
                else
                  for (final model in models)
                    ModelTile(
                      model: model,
                      isSelected: model.isSame(selected),
                      onTap: () => onSelected(model),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
