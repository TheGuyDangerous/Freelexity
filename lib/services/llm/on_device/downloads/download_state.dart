import '../storage/stored_model.dart';

class DownloadState {
  final int receivedBytes;
  final int totalBytes;
  final bool verifying;

  const DownloadState({
    required this.receivedBytes,
    required this.totalBytes,
    this.verifying = false,
  });

  double get fraction => totalBytes == 0 ? 0 : receivedBytes / totalBytes;
}

class DownloadOutcome {
  final String message;
  final StoredModel? stored;
  final bool paused;

  const DownloadOutcome(this.message, {this.stored, this.paused = false});

  bool get succeeded => stored != null;
}
