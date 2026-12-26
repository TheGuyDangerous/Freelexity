import 'package:material_ui/material_ui.dart';

import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../services/llm/on_device/model_loader.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';
import '../status/model_speed_label.dart';
import 'delete_model_button.dart';
import 'load_model_button.dart';
import 'use_model_button.dart';

class StoredModelActions extends StatelessWidget {
  final StoredModel model;
  final ModelManagerController controller;

  const StoredModelActions({
    super.key,
    required this.model,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final speed = controller.speedOf(model);
    final isBusy =
        controller.loadState == ModelLoadState.loading ||
        controller.isGenerating;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (speed != null) ModelSpeedLabel(model: model, speed: speed),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            UseModelButton(model: model, controller: controller),
            LoadModelButton(
              model: model,
              controller: controller,
              isBusy: isBusy,
            ),
            DeleteModelButton(
              model: model,
              controller: controller,
              isBusy: isBusy,
            ),
          ],
        ),
      ],
    );
  }
}
