import '../../../../l10n/l10n.dart';
import '../../../../utils/format/byte_format.dart';
import '../catalog/curated_model.dart';
import 'download_state.dart';
import 'model_download_errors.dart';
import 'model_downloads.dart';

extension DownloadControls on ModelDownloads {
  Future<void> start(CuratedModel model, {required bool requiresWifi}) async {
    final needed = await _neededBytes(model);
    if (!await device.hasRoomFor(needed)) {
      final size = formatBytes(needed, L10n.current);
      return end(model, message: L10n.current.downloadNoSpace(size));
    }

    final parts = await installer.store.partsOf(model);
    final state = DownloadState(
      receivedBytes: parts.receivedBytes,
      totalBytes: model.sizeBytes,
      requiresWifi: requiresWifi,
    );
    setState(model, state);
    if (!await downloader.enqueue(model, requiresWifi: requiresWifi)) {
      return end(model, message: downloadErrorMessage(null));
    }
    await permission.askOnce();
  }

  Future<int> _neededBytes(CuratedModel model) async {
    var needed = 0;
    for (final other in models) {
      if (other.id != model.id && stateOf(other) == null) continue;
      final parts = await installer.store.partsOf(other);
      needed += parts.totalBytes - parts.receivedBytes + parts.partBytes;
    }
    return needed;
  }

  Future<void> pause(CuratedModel model) => downloader.pause(model);

  Future<void> resume(CuratedModel model) async {
    final requiresWifi = stateOf(model)?.requiresWifi ?? true;
    if (await downloader.resume(model, requiresWifi: requiresWifi)) return;
    await start(model, requiresWifi: requiresWifi);
  }

  Future<void> cancel(CuratedModel model) async {
    await downloader.cancel(model);
    await discard(model);
  }

  Future<void> discard(CuratedModel model) async {
    if (await downloader.activeRecord(model) != null) return;
    await (await installer.store.partsOf(model)).delete();
    end(model);
  }
}
