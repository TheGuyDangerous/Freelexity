import 'package:material_ui/material_ui.dart';

import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';
import 'model_download_button.dart';
import 'model_download_progress.dart';
import 'stored_model_actions.dart';

class CuratedModelAction extends StatelessWidget {
  final CuratedModel model;
  final ModelManagerController controller;

  const CuratedModelAction({
    super.key,
    required this.model,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final download = controller.downloadOf(model);
    if (download != null) {
      return ModelDownloadProgress(
        model: model,
        download: download,
        onCancel: () => controller.cancelDownload(model),
      );
    }

    final storedModel = controller.storedFor(model);
    if (storedModel != null) {
      return StoredModelActions(model: storedModel, controller: controller);
    }

    return ModelDownloadButton(
      model: model,
      partialBytes: controller.partialBytesOf(model),
      onPressed: () => controller.download(model),
    );
  }
}
