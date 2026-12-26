import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../services/llm/on_device/model_loader.dart';
import '../../../../utils/format/byte_format.dart';
import 'model_status_row.dart';

class ModelStatusRows extends StatelessWidget {
  final ModelManagerController controller;

  const ModelStatusRows({super.key, required this.controller});

  String _freeRam(AppLocalizations l10n) {
    final memory = controller.memoryInfo;
    if (memory == null) return l10n.modelsRamUnknown;
    return l10n.modelsRamFree(
      formatBytes(memory.availableBytes, l10n),
      formatBytes(memory.totalBytes, l10n),
    );
  }

  String _modelInMemory(AppLocalizations l10n) {
    final file = '${controller.hostModelFile}';
    switch (controller.loadState) {
      case ModelLoadState.loading:
        return l10n.modelsLoadingFile(file);
      case ModelLoadState.loaded:
        return controller.isGenerating ? l10n.modelsSummarizing(file) : file;
      case ModelLoadState.failed:
        return l10n.modelLoadFailed(file, '${controller.loadError}');
      case ModelLoadState.unloaded:
        return l10n.modelsNoneLoaded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      children: [
        ModelStatusRow(
          icon: Iconsax.driver,
          label: l10n.modelsStorageUsed,
          value: formatBytes(controller.usedBytes, l10n),
          valueKey: const Key('storage-used'),
        ),
        ModelStatusRow(
          icon: Iconsax.ram,
          label: l10n.modelsDeviceRam,
          value: _freeRam(l10n),
          valueKey: const Key('device-ram'),
        ),
        ModelStatusRow(
          icon: Iconsax.cpu,
          label: l10n.modelsInMemory,
          value: _modelInMemory(l10n),
          valueKey: const Key('loaded-model'),
        ),
      ],
    );
  }
}
