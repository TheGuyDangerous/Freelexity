import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_import.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../common/glass/glass_button.dart';
import '../../../common/glass/glass_symbols.dart';

class ImportModelButton extends StatelessWidget {
  final ModelManagerController controller;

  const ImportModelButton({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isImporting = controller.isImporting;

    final text = isImporting ? l10n.modelsImporting : l10n.modelsImport;

    return GlassButton(
      text: text,
      symbol: GlassSymbols.importFile,
      isBusy: isImporting,
      onPressed: isImporting ? null : controller.importModel,
      fallback: OutlinedButton.icon(
        key: const Key('import-model'),
        onPressed: isImporting ? null : controller.importModel,
        icon: isImporting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Iconsax.import, size: 18),
        label: Text(text),
      ),
    );
  }
}
