import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';
import '../../../common/glass/glass_button.dart';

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

  void _change(bool isInMemory) =>
      isInMemory ? controller.unload() : controller.load(model);

  @override
  Widget build(BuildContext context) {
    final isInMemory = controller.isInMemory(model);
    final action = isInMemory ? 'unload' : 'load';
    final text = isInMemory
        ? context.l10n.modelsUnload
        : context.l10n.modelsLoad;
    final onPressed = isBusy ? null : () => _change(isInMemory);

    return GlassButton(
      text: text,
      onPressed: onPressed,
      fallback: TextButton(
        key: Key('$action-${model.fileName}'),
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }
}
