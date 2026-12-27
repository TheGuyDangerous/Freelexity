import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/download_commands.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../common/glass/glass_button.dart';

class CancelDownloadButton extends StatelessWidget {
  final CuratedModel model;
  final ModelManagerController controller;

  const CancelDownloadButton({
    super.key,
    required this.model,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return GlassButton(
      text: context.l10n.dialogCancel,
      onPressed: () => controller.cancelDownload(model),
      fallback: TextButton(
        key: Key('cancel-${model.id}'),
        onPressed: () => controller.cancelDownload(model),
        child: Text(context.l10n.dialogCancel),
      ),
    );
  }
}
