import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/number_formatter.dart';
import '../settings_info_dialog.dart';
import '../settings_panel.dart';
import '../settings_panel_title.dart';
import 'ambiguity_threshold_slider.dart';

class AmbiguityThresholdPanel extends StatelessWidget {
  final double threshold;
  final ValueChanged<double> onChanged;

  const AmbiguityThresholdPanel({
    super.key,
    required this.threshold,
    required this.onChanged,
  });

  void _showInfo(BuildContext context) {
    final l10n = context.l10n;
    SettingsInfoDialog.show(
      context,
      title: l10n.settingsAmbiguityDialogTitle,
      text: l10n.settingsAmbiguityDialogBody(
        formatNumber(1.0, l10n, decimalDigits: 1),
        formatNumber(0.0, l10n, decimalDigits: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SettingsPanel(
      children: [
        Row(
          children: [
            Expanded(
              child: SettingsPanelTitle(
                icon: Iconsax.slider,
                title: context.l10n.settingsAmbiguityThreshold,
              ),
            ),
            GestureDetector(
              onTap: () => _showInfo(context),
              child: Icon(
                Iconsax.info_circle,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AmbiguityThresholdSlider(threshold: threshold, onChanged: onChanged),
      ],
    );
  }
}
