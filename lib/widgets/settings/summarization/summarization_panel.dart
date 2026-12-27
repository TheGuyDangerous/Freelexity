import 'package:material_ui/material_ui.dart';

import '../../../utils/liquid_glass.dart';
import '../common/settings_heading.dart';
import '../common/settings_panel.dart';

class SummarizationPanel extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SummarizationPanel({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (LiquidGlass.isAvailable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [SettingsHeading(title), ...children],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SettingsPanel(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
