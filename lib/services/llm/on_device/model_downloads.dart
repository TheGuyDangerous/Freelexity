import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
import '../llm_settings.dart';
import 'model_catalog.dart';
import 'model_downloader.dart';
import 'model_store.dart';

class DownloadState {
  const DownloadState({
    required this.receivedBytes,
    required this.totalBytes,
    this.verifying = false,
  });

  final int receivedBytes;
  final int totalBytes;

  final bool verifying;

  double get fraction => totalBytes == 0 ? 0 : receivedBytes / totalBytes;
}

class DownloadOutcome {
  const DownloadOutcome._(this.message, {this.stored, this.paused = false});

  final StoredModel? stored;

  final bool paused;
  final String message;

  bool get succeeded => stored != null;
}

class ModelDownloads extends ChangeNotifier {
  ModelDownloads({ModelDownloader? downloader, LlmSettingsStore? settings})
    : _downloader = downloader ?? ModelDownloader(store: ModelStore()),
      _settings = settings ?? LlmSettingsStore();

  static final ModelDownloads instance = ModelDownloads();

  final ModelDownloader _downloader;
  final LlmSettingsStore _settings;

  final Map<String, DownloadState> _states = {};
  final Map<String, DownloadCancelToken> _tokens = {};
  final Map<String, Future<DownloadOutcome>> _running = {};

  DownloadState? stateOf(CuratedModel model) => _states[model.id];

  bool get isEmpty => _running.isEmpty;

  Future<DownloadOutcome> start(CuratedModel model, {int resumeFrom = 0}) =>
      _running[model.id] ??= _download(model, resumeFrom);

  void pause(CuratedModel model) => _tokens[model.id]?.cancel();

  Future<DownloadOutcome> _download(CuratedModel model, int resumeFrom) async {
    final token = DownloadCancelToken();
    _tokens[model.id] = token;
    _states[model.id] = DownloadState(
      receivedBytes: resumeFrom,
      totalBytes: model.sizeBytes,
    );
    notifyListeners();

    var lastShown = 0;
    try {
      final stored = await _downloader.download(
        model,
        cancelToken: token,
        onProgress: (received, total) {
          final done = received >= total;
          if (!done && received - lastShown < total ~/ 200) return;
          lastShown = received;
          _states[model.id] = DownloadState(
            receivedBytes: received,
            totalBytes: total,
            verifying: done,
          );
          notifyListeners();
        },
      );
      final settings = await _settings.load();
      if (settings.onDeviceModelFile == null) {
        await _settings.save(
          settings.copyWith(onDeviceModelFile: stored.fileName),
        );
      }
      return DownloadOutcome._(
        L10n.current.modelsReady(model.name),
        stored: stored,
      );
    } on DownloadCancelledException {
      return DownloadOutcome._(L10n.current.modelsDownloadPaused, paused: true);
    } on ModelDownloadException catch (e) {
      return DownloadOutcome._(e.message);
    } catch (e) {
      return DownloadOutcome._(L10n.current.modelsDownloadFailed('$e'));
    } finally {
      _states.remove(model.id);
      _tokens.remove(model.id);
      _running.removeWhere((id, _) => id == model.id);
      notifyListeners();
    }
  }
}
