import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../services/llm/on_device/downloads/download_state.dart';
import '../../../../utils/format/byte_format.dart';
import '../../../../utils/format/number_formatter.dart';

class ModelDownloadStatus extends StatelessWidget {
  final DownloadState download;
  final bool isOffline;
  final bool isOnMobileData;

  const ModelDownloadStatus({
    super.key,
    required this.download,
    required this.isOffline,
    required this.isOnMobileData,
  });

  String _status(AppLocalizations l10n) {
    final percent = formatPercent(download.fraction, l10n);
    if (download.isChecking) return l10n.modelsChecking;
    if (download.isPaused) return l10n.modelsPaused(percent);
    if (isOffline) return l10n.modelsWaitingNetwork;
    if (isOnMobileData && download.requiresWifi) return l10n.modelsWaitingWifi;
    return l10n.modelsProgress(
      formatBytes(download.receivedBytes, l10n),
      formatBytes(download.totalBytes, l10n),
      percent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(_status(context.l10n), style: theme.textTheme.bodySmall);
  }
}
