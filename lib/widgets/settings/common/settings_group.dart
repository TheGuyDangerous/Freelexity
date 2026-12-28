import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import '../../common/glass/glass_dividers.dart';
import 'settings_card.dart';

class SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double dividerIndent;

  const SettingsGroup({
    super.key,
    required this.children,
    this.spacing = 16,
    this.dividerIndent = 58,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing,
        children: children,
      );
    }

    return SettingsCard(
      child: GlassDividers(indent: dividerIndent, children: children),
    );
  }
}
