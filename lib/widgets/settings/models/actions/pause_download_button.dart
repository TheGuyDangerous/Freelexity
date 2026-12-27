import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../screens/settings/models/download_commands.dart';
import '../../../../screens/settings/models/model_manager_controller.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../common/glass/glass_button.dart';

class PauseDownloadButton extends StatelessWidget {
  final CuratedModel model;
  final bool isPaused;
  final ModelManagerController controller;

  const PauseDownloadButton({
    super.key,
    required this.model,
    required this.isPaused,
    required this.controller,
  });

  void _change() => isPaused
      ? controller.resumeDownload(model)
      : controller.pauseDownload(model);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final text = isPaused ? l10n.modelsContinue : l10n.modelsPause;

    return GlassButton(
      text: text,
      onPressed: _change,
      fallback: TextButton(
        key: Key('pause-${model.id}'),
        onPressed: _change,
        child: Text(text),
      ),
    );
  }
}
