import 'package:flutter/foundation.dart';

import 'model_download_errors.dart';

class DownloadCancelToken {
  bool _cancelled = false;
  VoidCallback? onCancel;

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    onCancel?.call();
  }

  void throwIfCancelled() {
    if (_cancelled) throw const DownloadCancelledException();
  }
}
