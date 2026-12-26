import 'package:flutter/foundation.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/format/byte_format.dart';
import '../catalog/curated_model.dart';
import '../catalog/model_catalog.dart';
import 'download_device.dart';
import 'download_state.dart';
import 'model_download_errors.dart';
import 'model_downloader.dart';
import 'model_installer.dart';
import 'network_watch.dart';
import 'notification_permission.dart';

class ModelDownloads extends ChangeNotifier {
  static final ModelDownloads instance = ModelDownloads();

  final List<CuratedModel> models;
  final ModelDownloader downloader;
  final ModelInstaller installer;
  final DownloadDevice device;
  final NetworkWatch network;
  final NotificationPermission permission;

  final Map<String, DownloadState> _states = {};
  String? _message;

  ModelDownloads({
    this.models = curatedModels,
    ModelDownloader? downloader,
    ModelInstaller? installer,
    NetworkWatch? network,
    this.device = const DownloadDevice(),
    this.permission = const NotificationPermission(),
  }) : downloader = downloader ?? ModelDownloader(),
       installer = installer ?? ModelInstaller(),
       network = network ?? NetworkWatch() {
    this.network.addListener(notifyListeners);
  }

  int get activeCount => _states.length;

  DownloadState? stateOf(CuratedModel model) => _states[model.id];

  String? takeMessage() {
    final message = _message;
    _message = null;
    return message;
  }

  void setState(CuratedModel model, DownloadState state) {
    _states[model.id] = state;
    notifyListeners();
  }

  void end(CuratedModel model, {String? message}) {
    _states.remove(model.id);
    _message = message ?? _message;
    notifyListeners();
  }

  Future<void> start(CuratedModel model, {required bool requiresWifi}) async {
    final parts = await installer.store.partsOf(model);
    final needed = parts.totalBytes - parts.receivedBytes + parts.partBytes;
    if (!await device.hasRoomFor(needed)) {
      final size = formatBytes(needed, L10n.current);
      return end(model, message: L10n.current.downloadNoSpace(size));
    }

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

  Future<void> pause(CuratedModel model) => downloader.pause(model);

  Future<void> resume(CuratedModel model) async {
    if (await downloader.resume(model)) return;
    await start(model, requiresWifi: stateOf(model)?.requiresWifi ?? true);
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
