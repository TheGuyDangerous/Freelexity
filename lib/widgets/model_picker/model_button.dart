import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/answer_model.dart';
import '../../services/llm/answer_models.dart';
import '../../services/llm/llm_changes.dart';
import '../../utils/liquid_glass.dart';
import 'glass_model_button.dart';
import 'model_sheet.dart';

class ModelButton extends StatefulWidget {
  const ModelButton({super.key});

  @override
  State<ModelButton> createState() => _ModelButtonState();
}

class _ModelButtonState extends State<ModelButton> {
  AnswerModel? _model;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    llmChanges.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    llmChanges.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final model = await AnswerModels().selected();
    if (!mounted) return;
    setState(() {
      _model = model;
      _isLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) return const SizedBox(height: kMinInteractiveDimension);

    if (LiquidGlass.isAvailable) {
      return GlassModelButton(
        modelName: _model?.name,
        onPressed: () => ModelSheet.show(context),
      );
    }

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final model = _model;
    final name = model?.name ?? l10n.modelChoose;

    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: model == null
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant,
        padding: const EdgeInsetsDirectional.only(end: 8),
      ),
      onPressed: () => ModelSheet.show(context),
      icon: const Icon(Iconsax.arrow_down_1, size: 16),
      iconAlignment: IconAlignment.end,
      label: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        semanticsLabel: model == null ? null : l10n.modelButtonLabel(name),
      ),
    );
  }
}
