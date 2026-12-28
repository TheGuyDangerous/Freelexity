import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';
import '../../../../utils/format/byte_format.dart';
import '../../../common/glass/glass_alert_action.dart';
import '../../../common/glass/glass_button.dart';
import '../../../common/glass/show_glass_alert.dart';
import 'delete_model_dialog.dart';

class DeleteModelButton extends StatelessWidget {
  final StoredModel model;
  final ModelManagerController controller;
  final bool isBusy;

  const DeleteModelButton({
    super.key,
    required this.model,
    required this.controller,
    required this.isBusy,
  });

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final isConfirmed = await showGlassAlert<bool>(
      context: context,
      title: l10n.modelsDeleteTitle(model.displayName),
      text: l10n.modelsDeleteBody(formatBytes(model.sizeBytes, l10n)),
      actions: [
        GlassAlertAction(
          value: false,
          title: l10n.dialogCancel,
          isCancel: true,
        ),
        GlassAlertAction(
          value: true,
          title: l10n.dialogDelete,
          isDestructive: true,
        ),
      ],
      fallback: (_) => DeleteModelDialog(model: model),
    );
    if (isConfirmed ?? false) await controller.delete(model);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassButton(
      text: context.l10n.dialogDelete,
      isDestructive: true,
      onPressed: isBusy ? null : () => _confirmDelete(context),
      fallback: TextButton(
        key: Key('delete-${model.fileName}'),
        onPressed: isBusy ? null : () => _confirmDelete(context),
        style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
        child: Text(context.l10n.dialogDelete),
      ),
    );
  }
}
