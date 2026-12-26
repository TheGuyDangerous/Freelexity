import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_import.dart';
import '../../../../screens/settings/models/model_manager_view_model.dart';

class ImportModelButton extends StatelessWidget {
  final ModelManagerViewModel viewModel;

  const ImportModelButton({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isImporting = viewModel.isImporting;

    return OutlinedButton.icon(
      key: const Key('import-model'),
      onPressed: isImporting ? null : viewModel.importModel,
      icon: isImporting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Iconsax.import, size: 18),
      label: Text(isImporting ? l10n.modelsImporting : l10n.modelsImport),
    );
  }
}
