import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';
import '../../../common/glass/glass_button.dart';
import '../../../common/glass/glass_style.dart';
import '../status/model_in_use_label.dart';

class UseModelButton extends StatelessWidget {
  final StoredModel model;
  final ModelManagerController controller;

  const UseModelButton({
    super.key,
    required this.model,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    if (controller.isSelected(model)) {
      return ModelInUseLabel(key: Key('in-use-${model.fileName}'));
    }

    return GlassButton(
      text: context.l10n.modelsUse,
      style: GlassStyle.prominent,
      onPressed: () => controller.select(model),
      fallback: FilledButton.tonal(
        key: Key('use-${model.fileName}'),
        onPressed: () => controller.select(model),
        child: Text(context.l10n.modelsUse),
      ),
    );
  }
}
