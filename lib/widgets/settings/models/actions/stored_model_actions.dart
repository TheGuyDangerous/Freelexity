import 'package:material_ui/material_ui.dart';

import '../../../../screens/settings/models/model_manager_view_model.dart';
import 'delete_model_button.dart';
import 'load_model_button.dart';
import '../status/model_speed_label.dart';
import 'use_model_button.dart';
import '../../../../services/llm/on_device/model_loader.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';

class StoredModelActions extends StatelessWidget {
  final StoredModel model;
  final ModelManagerViewModel viewModel;

  const StoredModelActions({
    super.key,
    required this.model,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final speed = viewModel.speedOf(model);
    final isBusy =
        viewModel.loadState == ModelLoadState.loading || viewModel.isGenerating;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (speed != null) ModelSpeedLabel(model: model, speed: speed),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            UseModelButton(model: model, viewModel: viewModel),
            LoadModelButton(model: model, viewModel: viewModel, isBusy: isBusy),
            DeleteModelButton(
              model: model,
              viewModel: viewModel,
              isBusy: isBusy,
            ),
          ],
        ),
      ],
    );
  }
}
