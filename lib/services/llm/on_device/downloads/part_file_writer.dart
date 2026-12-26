import 'dart:async';
import 'dart:io';

import '../../../../l10n/l10n.dart';
import 'download_cancel_token.dart';
import 'model_download_errors.dart';

typedef DownloadProgress = void Function(int receivedBytes, int totalBytes);

class PartFileWriter {
  final RandomAccessFile file;
  final int totalBytes;
  final DownloadProgress? onProgress;
  final DownloadCancelToken? cancelToken;

  final Completer<void> _done = Completer<void>();
  Future<void> _writing = Future<void>.value();
  late final StreamSubscription<List<int>> _subscription;
  int _received;

  PartFileWriter(
    this.file, {
    required int offset,
    required this.totalBytes,
    this.onProgress,
    this.cancelToken,
  }) : _received = offset;

  Future<void> write(Stream<List<int>> chunks) async {
    onProgress?.call(_received, totalBytes);
    _subscription = chunks.listen(
      _writeChunk,
      onError: _failInterrupted,
      onDone: _finish,
      cancelOnError: true,
    );
    cancelToken?.onCancel = () => _stop(const DownloadCancelledException());

    try {
      await _done.future;
    } finally {
      cancelToken?.onCancel = null;
      await _writing;
      await file.close();
    }
  }

  void _writeChunk(List<int> chunk) {
    _subscription.pause();
    _writing = file.writeFrom(chunk).then((_) {
      _received += chunk.length;
      onProgress?.call(_received, totalBytes);
      _subscription.resume();
    }, onError: (Object error) => _stop(downloadSaveFailed(error)));
  }

  void _failInterrupted(Object error) => _finish(
    error is TimeoutException
        ? ModelDownloadException(L10n.current.downloadStalled)
        : downloadInterrupted(),
  );

  void _stop(Exception error) {
    _subscription.cancel();
    _finish(error);
  }

  void _finish([Exception? error]) {
    if (_done.isCompleted) return;
    if (error == null) {
      _done.complete();
    } else {
      _done.completeError(error);
    }
  }
}
