import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/number_formatter.dart';
import '../muted_style.dart';

class AmbiguityThresholdSlider extends StatelessWidget {
  final double threshold;
  final ValueChanged<double> onChanged;

  const AmbiguityThresholdSlider({
    super.key,
    required this.threshold,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final labelStyle = mutedStyle(theme, theme.textTheme.bodySmall);

    return Row(
      children: [
        Text(l10n.settingsThresholdLow, style: labelStyle),
        Expanded(
          child: Slider(
            value: threshold,
            onChanged: onChanged,
            min: 0.1,
            max: 0.9,
            divisions: 8,
            label: formatNumber(threshold, l10n, decimalDigits: 1),
            activeColor: theme.colorScheme.primary,
          ),
        ),
        Text(l10n.settingsThresholdHigh, style: labelStyle),
      ],
    );
  }
}
