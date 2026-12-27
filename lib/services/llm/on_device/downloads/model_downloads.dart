import 'package:flutter/foundation.dart';

import '../catalog/curated_model.dart';
import '../catalog/model_catalog.dart';
import 'download_device.dart';
import 'download_state.dart';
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
}
