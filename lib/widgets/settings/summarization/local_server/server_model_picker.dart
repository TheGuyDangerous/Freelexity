import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';

class ServerModelPicker extends StatelessWidget {
  final List<String> models;
  final ValueChanged<String> onSelected;

  const ServerModelPicker({
    super.key,
    required this.models,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      key: const Key('server-model-picker'),
      icon: const Icon(Icons.arrow_drop_down),
      tooltip: context.l10n.summarizationServerModelsTooltip,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final model in models)
          PopupMenuItem(value: model, child: Text(model)),
      ],
    );
  }
}
