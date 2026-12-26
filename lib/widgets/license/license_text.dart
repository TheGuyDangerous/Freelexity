import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'license_point.dart';

class LicenseText extends StatelessWidget {
  const LicenseText({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.licenseGrant, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        LicensePoint(text: l10n.licenseCondition1),
        LicensePoint(text: l10n.licenseCondition2),
        LicensePoint(text: l10n.licenseCondition3),
        const SizedBox(height: 24),
        Text(
          l10n.licenseDisclaimer,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
