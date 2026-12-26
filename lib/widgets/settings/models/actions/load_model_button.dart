import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';

class LoadModelButton extends StatelessWidget {
  final StoredModel model;
  final ModelManagerController controller;
  final bool isBusy;

  const LoadModelButton({
    super.key,
    required this.model,
    required this.controller,
    required this.isBusy,
  });

  @override
  Widget build(BuildContext context) {
    if (controller.isInMemory(model)) {
      return TextButton(
        key: Key('unload-${model.fileName}'),
        onPressed: isBusy ? null : controller.unload,
        child: Text(context.l10n.modelsUnload),
      );
    }

    return TextButton(
      key: Key('load-${model.fileName}'),
      onPressed: isBusy ? null : () => controller.load(model),
      child: Text(context.l10n.modelsLoad),
    );
  }
}
