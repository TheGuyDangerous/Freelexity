import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_view_model.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';
import '../status/model_in_use_label.dart';

class UseModelButton extends StatelessWidget {
  final StoredModel model;
  final ModelManagerViewModel viewModel;

  const UseModelButton({
    super.key,
    required this.model,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    if (viewModel.isSelected(model)) {
      return ModelInUseLabel(key: Key('in-use-${model.fileName}'));
    }

    return FilledButton.tonal(
      key: Key('use-${model.fileName}'),
      onPressed: () => viewModel.select(model),
      child: Text(context.l10n.modelsUse),
    );
  }
}
