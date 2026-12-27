import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/download_commands.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../../utils/format/byte_format.dart';
import '../../../../utils/format/number_formatter.dart';
import '../../../common/glass/glass_button.dart';
import '../../../common/glass/glass_symbols.dart';
import 'mobile_data_dialog.dart';

class ModelDownloadButton extends StatelessWidget {
  final CuratedModel model;
  final ModelManagerController controller;

  const ModelDownloadButton({
    super.key,
    required this.model,
    required this.controller,
  });

  Future<void> _download(BuildContext context) async {
    if (!controller.isOnMobileData) return controller.download(model);
    final useMobileData = await showDialog<bool>(
      context: context,
      builder: (_) => MobileDataDialog(model: model),
    );
    if (useMobileData == null) return;
    await controller.download(model, requiresWifi: !useMobileData);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final partialBytes = controller.partialBytesOf(model);

    final text = partialBytes > 0
        ? l10n.modelsResume(formatPercent(partialBytes / model.sizeBytes, l10n))
        : l10n.modelsDownload(formatBytes(model.sizeBytes, l10n));

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GlassButton(
        text: text,
        symbol: GlassSymbols.download,
        onPressed: () => _download(context),
        fallback: FilledButton.icon(
          key: Key('download-${model.id}'),
          onPressed: () => _download(context),
          icon: const Icon(Iconsax.document_download, size: 18),
          label: Text(text),
        ),
      ),
    );
  }
}
