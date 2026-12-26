import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/format/byte_format.dart';
import '../../../../services/llm/on_device/storage/stored_model.dart';

class DeleteModelDialog extends StatelessWidget {
  final StoredModel model;

  const DeleteModelDialog({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.modelsDeleteTitle(model.displayName)),
      content: Text(l10n.modelsDeleteBody(formatBytes(model.sizeBytes, l10n))),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.dialogCancel),
        ),
        TextButton(
          key: const Key('confirm-delete'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.dialogDelete),
        ),
      ],
    );
  }
}
