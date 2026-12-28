import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import '../common/settings_heading.dart';

class ModelsHeading extends StatelessWidget {
  final String text;

  const ModelsHeading(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    if (LiquidGlass.isAvailable) return SettingsHeading(text);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 24, bottom: 12, start: 4),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
