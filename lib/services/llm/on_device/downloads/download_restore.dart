import 'dart:math';

import 'package:background_downloader/background_downloader.dart';

import '../catalog/curated_model.dart';
import 'download_state.dart';
import 'download_updates.dart';
import 'model_downloads.dart';

extension DownloadRestore on ModelDownloads {
  Future<void> restore() async {
    await network.start();
    await downloader.start(onStatus: onStatus, onProgress: onProgress);
    final isLost = await device.hasLostDownloads();
    for (final model in models) {
      await _restoreModel(model, isLost: isLost);
    }
  }

  Future<void> _restoreModel(CuratedModel model, {required bool isLost}) async {
    final record = await downloader.activeRecord(model);
    final parts = await installer.store.partsOf(model);
    if (record == null) {
      if (parts.receivedBytes == 0) await parts.delete();
      return finish(model);
    }
    if (stateOf(model) != null) return;

    final isPaused = record.status == TaskStatus.paused;
    final requiresWifi = record.task.requiresWiFi;
    final lastSeen = (record.progress * model.sizeBytes).round();
    setState(
      model,
      DownloadState(
        receivedBytes: max(parts.receivedBytes, lastSeen),
        totalBytes: model.sizeBytes,
        step: isPaused ? DownloadStep.paused : DownloadStep.running,
        requiresWifi: requiresWifi,
      ),
    );
    if (isPaused) return;
    if (parts.isComplete || isLost) {
      await downloader.enqueue(model, requiresWifi: requiresWifi);
    }
  }
}
