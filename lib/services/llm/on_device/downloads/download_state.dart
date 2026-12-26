enum DownloadStep { running, paused, checking }

class DownloadState {
  final int receivedBytes;
  final int totalBytes;
  final DownloadStep step;
  final bool requiresWifi;

  const DownloadState({
    required this.receivedBytes,
    required this.totalBytes,
    this.step = DownloadStep.running,
    this.requiresWifi = false,
  });

  bool get isPaused => step == DownloadStep.paused;
  bool get isChecking => step == DownloadStep.checking;

  double get fraction => totalBytes == 0 ? 0 : receivedBytes / totalBytes;

  DownloadState copyWith({int? receivedBytes, DownloadStep? step}) =>
      DownloadState(
        receivedBytes: receivedBytes ?? this.receivedBytes,
        totalBytes: totalBytes,
        step: step ?? this.step,
        requiresWifi: requiresWifi,
      );
}
