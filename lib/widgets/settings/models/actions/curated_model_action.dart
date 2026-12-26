import 'package:material_ui/material_ui.dart';

import '../../../../screens/settings/models/model_manager_view_model.dart';
import 'model_download_button.dart';
import 'model_download_progress.dart';
import 'stored_model_actions.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';

class CuratedModelAction extends StatelessWidget {
  final CuratedModel model;
  final ModelManagerViewModel viewModel;

  const CuratedModelAction({
    super.key,
    required this.model,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final download = viewModel.downloadOf(model);
    if (download != null) {
      return ModelDownloadProgress(
        model: model,
        download: download,
        onCancel: () => viewModel.cancelDownload(model),
      );
    }

    final storedModel = viewModel.storedFor(model);
    if (storedModel != null) {
      return StoredModelActions(model: storedModel, viewModel: viewModel);
    }

    return ModelDownloadButton(
      model: model,
      partialBytes: viewModel.partialBytesOf(model),
      onPressed: () => viewModel.download(model),
    );
  }
}
