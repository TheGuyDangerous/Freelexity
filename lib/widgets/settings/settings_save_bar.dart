import 'package:material_ui/material_ui.dart';

import '../../utils/liquid_glass.dart';
import '../common/glass/glass_surface.dart';
import 'settings_save_message.dart';

class SettingsSaveBar extends StatelessWidget {
  final VoidCallback onSave;

  const SettingsSaveBar({super.key, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = SettingsSaveMessage(onSave: onSave);

    if (!LiquidGlass.isAvailable) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: message,
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: GlassSurface(
          fallback: message,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 20, end: 4),
            child: message,
          ),
        ),
      ),
    );
  }
}
