import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/model_manager_view_model.dart';
import 'delete_model_dialog.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';
import '../../../../screens/settings/models/stored_model_commands.dart';

class DeleteModelButton extends StatelessWidget {
  final StoredModel model;
  final ModelManagerViewModel viewModel;
  final bool isBusy;

  const DeleteModelButton({
    super.key,
    required this.model,
    required this.viewModel,
    required this.isBusy,
  });

  Future<void> _confirmDelete(BuildContext context) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteModelDialog(model: model),
    );
    if (isConfirmed ?? false) await viewModel.delete(model);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextButton(
      key: Key('delete-${model.fileName}'),
      onPressed: isBusy ? null : () => _confirmDelete(context),
      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
      child: Text(context.l10n.dialogDelete),
    );
  }
}
