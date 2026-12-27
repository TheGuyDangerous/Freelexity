import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_download_errors.dart';

void main() {
  test('explains every kind of failure', () {
    const full = FileSystemException(
      'Write failed',
      '/models/a.gguf.part',
      OSError('No space left on device', 28),
    );

    expect(downloadErrorMessage(TaskHttpException('', 503)), contains('503'));
    expect(
      downloadErrorMessage(full),
      contains('(No space left on device). Free up some storage'),
    );
    expect(
      downloadErrorMessage(TaskFileSystemException('disk full')),
      contains('(disk full)'),
    );
    expect(
      downloadErrorMessage(TaskConnectionException('timed out')),
      contains('interrupted'),
    );
    expect(downloadErrorMessage(null), contains('interrupted'));
  });
}
