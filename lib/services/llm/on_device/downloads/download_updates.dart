import 'package:background_downloader/background_downloader.dart';

import '../../../../l10n/l10n.dart';
import '../catalog/curated_model.dart';
import 'download_controls.dart';
import 'download_state.dart';
import 'model_download_errors.dart';
import 'model_downloads.dart';

extension DownloadUpdates on ModelDownloads {
  void onProgress(TaskProgressUpdate update) {
    final model = _modelOf(update.task);
    final state = model == null ? null : stateOf(model);
    if (model == null || state == null || state.isChecking) return;
    if (update.progress < 0 || update.progress >= 1) return;
    final received = (update.progress * model.sizeBytes).round();
    setState(model, state.copyWith(receivedBytes: received));
  }

  Future<void> onStatus(TaskStatusUpdate update) async {
    final model = _modelOf(update.task);
    if (model == null) return;
    final state =
        stateOf(model) ??
        DownloadState(
          receivedBytes: 0,
          totalBytes: model.sizeBytes,
          requiresWifi: update.task.requiresWiFi,
        );
    switch (update.status) {
      case TaskStatus.enqueued || TaskStatus.running:
        setState(model, state.copyWith(step: DownloadStep.running));
      case TaskStatus.paused:
        setState(model, state.copyWith(step: DownloadStep.paused));
      case TaskStatus.complete:
        await finish(model);
      case TaskStatus.canceled:
        await discard(model);
      case TaskStatus.failed || TaskStatus.notFound:
        end(model, message: downloadErrorMessage(update.exception));
      case TaskStatus.waitingToRetry:
    }
  }

  Future<void> finish(CuratedModel model) async {
    final parts = await installer.store.partsOf(model);
    if (!parts.isComplete || (stateOf(model)?.isChecking ?? false)) return;
    setState(
      model,
      DownloadState(
        receivedBytes: model.sizeBytes,
        totalBytes: model.sizeBytes,
        step: DownloadStep.checking,
      ),
    );
    try {
      await installer.install(model, parts);
      end(model, message: L10n.current.modelsReady(model.name));
    } catch (e) {
      end(model, message: downloadErrorMessage(e));
    }
  }

  CuratedModel? _modelOf(Task task) =>
      models.where((model) => model.id == task.taskId).firstOrNull;
}
