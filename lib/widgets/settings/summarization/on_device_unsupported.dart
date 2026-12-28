import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../common/panel_card.dart';
import 'summarization_panel.dart';

class OnDeviceUnsupported extends StatelessWidget {
  const OnDeviceUnsupported({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SummarizationPanel(
      title: l10n.summarizationOnDeviceTitle,
      children: [
        PanelCard(
          child: Row(
            key: const Key('on-device-unsupported'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Iconsax.warning_2, color: theme.colorScheme.error),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.onDeviceUnsupportedCpu,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
