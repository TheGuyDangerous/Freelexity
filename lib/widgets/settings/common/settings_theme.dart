import 'package:material_ui/material_ui.dart';

import '../../../theme/grouped_theme.dart';
import '../../../utils/liquid_glass.dart';

class SettingsTheme extends StatelessWidget {
  final Widget child;

  const SettingsTheme({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return child;

    return Theme(data: groupedTheme(context), child: child);
  }
}
