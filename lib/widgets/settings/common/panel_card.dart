import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import 'settings_card.dart';

class PanelCard extends StatelessWidget {
  final Widget child;

  const PanelCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return child;

    return SettingsCard(
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}
