import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/format/byte_format.dart';
import '../../../../utils/format/number_formatter.dart';
import '../../../../services/llm/on_device/downloads/download_state.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';

class ModelDownloadProgress extends StatelessWidget {
  final CuratedModel model;
  final DownloadState download;
  final VoidCallback onCancel;

  const ModelDownloadProgress({
    super.key,
    required this.model,
    required this.download,
    required this.onCancel,
  });

  String _status(AppLocalizations l10n) {
    if (download.verifying) return l10n.modelsChecking;
    return l10n.modelsProgress(
      formatBytes(download.receivedBytes, l10n),
      formatBytes(download.totalBytes, l10n),
      formatPercent(download.fraction, l10n),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          key: Key('progress-${model.id}'),
          value: download.verifying ? null : download.fraction,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(_status(l10n), style: theme.textTheme.bodySmall),
            ),
            TextButton(
              key: Key('cancel-${model.id}'),
              onPressed: download.verifying ? null : onCancel,
              child: Text(l10n.dialogCancel),
            ),
          ],
        ),
      ],
    );
  }
}
