import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_view_model.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';

class LoadModelButton extends StatelessWidget {
  final StoredModel model;
  final ModelManagerViewModel viewModel;
  final bool isBusy;

  const LoadModelButton({
    super.key,
    required this.model,
    required this.viewModel,
    required this.isBusy,
  });

  @override
  Widget build(BuildContext context) {
    if (viewModel.isInMemory(model)) {
      return TextButton(
        key: Key('unload-${model.fileName}'),
        onPressed: isBusy ? null : viewModel.unload,
        child: Text(context.l10n.modelsUnload),
      );
    }

    return TextButton(
      key: Key('load-${model.fileName}'),
      onPressed: isBusy ? null : () => viewModel.load(model),
      child: Text(context.l10n.modelsLoad),
    );
  }
}
