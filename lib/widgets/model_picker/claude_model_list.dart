import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/answer_model.dart';
import '../../services/llm/claude/claude_models.dart';
import '../common/glass/glass_dividers.dart';
import 'model_tile.dart';

class ClaudeModelList extends StatelessWidget {
  final List<AnswerModel> models;
  final AnswerModel? selected;
  final ValueChanged<AnswerModel> onSelected;

  const ClaudeModelList({
    super.key,
    required this.models,
    required this.selected,
    required this.onSelected,
  });

  String? _hintFor(AnswerModel model, AppLocalizations l10n) =>
      switch (claudeModelLine(model.id)) {
        'opus' => l10n.modelHintOpus,
        'sonnet' => l10n.modelHintSonnet,
        'haiku' => l10n.modelHintHaiku,
        'fable' => l10n.modelHintFable,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = <String>{};
    final shown = <ModelTile>[];
    final older = <ModelTile>[];
    for (final model in models) {
      final isNewest = lines.add(claudeModelLine(model.id));
      final isSelected = model.isSame(selected);
      (isNewest || isSelected ? shown : older).add(
        ModelTile(
          model: model,
          hint: isNewest ? _hintFor(model, l10n) : null,
          isSelected: isSelected,
          onTap: () => onSelected(model),
        ),
      );
    }

    return GlassDividers(
      children: [
        ...shown,
        if (older.isNotEmpty)
          ExpansionTile(
            title: Text(l10n.modelMoreClaude),
            shape: const Border(),
            children: older,
          ),
      ],
    );
  }
}
