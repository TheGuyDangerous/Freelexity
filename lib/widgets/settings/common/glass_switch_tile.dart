import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/liquid_glass.dart';
import '../../common/glass/glass_icon_button.dart';
import '../../common/glass/glass_style.dart';
import '../../common/glass/glass_switch.dart';
import '../../common/glass/glass_symbols.dart';
import 'settings_row.dart';

class GlassSwitchTile extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onInfoPressed;
  final Widget fallback;

  const GlassSwitchTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.value,
    required this.onChanged,
    required this.fallback,
    this.onInfoPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlass.isAvailable) return fallback;
    const nothing = SizedBox.shrink();

    return SettingsRow(
      title: title,
      description: description,
      icon: icon,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (onInfoPressed != null)
            GlassIconButton(
              symbol: GlassSymbols.info,
              label: context.l10n.settingsMoreInfo,
              style: GlassStyle.plain,
              onPressed: onInfoPressed,
              fallback: nothing,
            ),
          GlassSwitch(
            value: value,
            label: title,
            onChanged: onChanged,
            fallback: nothing,
          ),
        ],
      ),
    );
  }
}
