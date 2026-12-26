import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/format/byte_format.dart';
import '../../../../utils/format/number_formatter.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';

class ModelDownloadButton extends StatelessWidget {
  final CuratedModel model;
  final int partialBytes;
  final VoidCallback onPressed;

  const ModelDownloadButton({
    super.key,
    required this.model,
    required this.partialBytes,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.icon(
        key: Key('download-${model.id}'),
        onPressed: onPressed,
        icon: const Icon(Iconsax.document_download, size: 18),
        label: Text(
          partialBytes > 0
              ? l10n.modelsResume(
                  formatPercent(partialBytes / model.sizeBytes, l10n),
                )
              : l10n.modelsDownload(formatBytes(model.sizeBytes, l10n)),
        ),
      ),
    );
  }
}
