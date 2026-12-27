import '../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../services/llm/on_device/downloads/download_controls.dart';
import '../../../services/llm/on_device/downloads/download_state.dart';
import 'model_manager_controller.dart';

extension DownloadCommands on ModelManagerController {
  bool get isOffline => downloads.network.isOffline;
  bool get isOnMobileData => downloads.network.isMobile;

  DownloadState? downloadOf(CuratedModel model) => downloads.stateOf(model);

  Future<void> download(CuratedModel model, {bool requiresWifi = true}) =>
      downloads.start(model, requiresWifi: requiresWifi);

  Future<void> pauseDownload(CuratedModel model) => downloads.pause(model);

  Future<void> resumeDownload(CuratedModel model) => downloads.resume(model);

  Future<void> cancelDownload(CuratedModel model) => downloads.cancel(model);
}
