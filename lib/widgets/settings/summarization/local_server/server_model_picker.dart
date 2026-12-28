import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../common/glass/glass_menu_button.dart';
import '../../../common/glass/glass_menu_item.dart';
import '../../../common/glass/glass_style.dart';
import '../../../common/glass/glass_symbols.dart';

class ServerModelPicker extends StatelessWidget {
  final List<String> models;
  final String selected;
  final ValueChanged<String> onSelected;

  const ServerModelPicker({
    super.key,
    required this.models,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.summarizationServerModelsTooltip;

    return GlassMenuButton<String>(
      symbol: GlassSymbols.choose,
      label: label,
      style: GlassStyle.plain,
      items: [
        for (final model in models)
          GlassMenuItem(
            value: model,
            title: model,
            isSelected: model == selected,
          ),
      ],
      onSelected: onSelected,
      fallback: PopupMenuButton<String>(
        key: const Key('server-model-picker'),
        icon: const Icon(Icons.arrow_drop_down),
        tooltip: label,
        onSelected: onSelected,
        itemBuilder: (_) => [
          for (final model in models)
            PopupMenuItem(value: model, child: Text(model)),
        ],
      ),
    );
  }
}
