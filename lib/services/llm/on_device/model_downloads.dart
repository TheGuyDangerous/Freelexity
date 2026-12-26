import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
import '../llm_settings.dart';
import 'model_catalog.dart';
import 'model_downloader.dart';
import 'model_store.dart';

/// Progress of one running download.
class DownloadState {
  const DownloadState({
    required this.receivedBytes,
    required this.totalBytes,
    this.verifying = false,
  });

  final int receivedBytes;
  final int totalBytes;

  /// True once all bytes are in and the checksum is being computed.
  final bool verifying;

  double get fraction => totalBytes == 0 ? 0 : receivedBytes / totalBytes;
}

/// How a download ended, with a message for the user in the app's
/// language.
class DownloadOutcome {
  const DownloadOutcome._(this.message, {this.stored, this.paused = false});

  /// The finished model, or null when the download did not finish.
  final StoredModel? stored;

  /// Whether the user paused it; it resumes where it stopped.
  final bool paused;
  final String message;

  bool get succeeded => stored != null;
}

/// The model downloads of the whole app.
///
/// The model manager starts and shows them, but they belong to the app,
/// not to the screen: leaving the model manager no longer stops a download
/// of a gigabyte or more halfway. They do stop when the app is closed and
/// resume from where they were the next time.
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

  /// Progress of [model], or null when it is not downloading.
  DownloadState? stateOf(CuratedModel model) => _states[model.id];

  bool get isEmpty => _running.isEmpty;

  /// Downloads [model], resuming a stopped download, and selects it for
  /// summaries when no model is selected yet. A second call while it runs
  /// waits for the same download.
  Future<DownloadOutcome> start(CuratedModel model, {int resumeFrom = 0}) =>
      _running[model.id] ??= _download(model, resumeFrom);

  /// Stops [model]'s download; it resumes from where it stopped.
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
          // Redraw about every half percent, not for every 64 KB chunk.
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
