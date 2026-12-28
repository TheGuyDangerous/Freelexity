import 'package:material_ui/material_ui.dart';

import '../../../../screens/settings/models/download_commands.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../../services/llm/on_device/downloads/download_state.dart';
import '../../../../utils/liquid_glass.dart';
import '../../../common/glass/glass_progress.dart';
import 'cancel_download_button.dart';
import 'model_download_status.dart';
import 'pause_download_button.dart';

class ModelDownloadProgress extends StatelessWidget {
  final CuratedModel model;
  final DownloadState download;
  final ModelManagerController controller;

  const ModelDownloadProgress({
    super.key,
    required this.model,
    required this.download,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final progress = download.isChecking ? null : download.fraction;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassProgress(
          value: progress,
          fallback: LinearProgressIndicator(
            key: Key('progress-${model.id}'),
            value: progress,
          ),
        ),
        const SizedBox(height: 8),
        ModelDownloadStatus(
          download: download,
          isOffline: controller.isOffline,
          isOnMobileData: controller.isOnMobileData,
        ),
        if (!download.isChecking)
          Wrap(
            alignment: WrapAlignment.end,
            spacing: LiquidGlass.isAvailable ? 8 : 0,
            runSpacing: LiquidGlass.isAvailable ? 8 : 0,
            children: [
              PauseDownloadButton(
                model: model,
                isPaused: download.isPaused,
                controller: controller,
              ),
              CancelDownloadButton(model: model, controller: controller),
            ],
          ),
      ],
    );
  }
}
