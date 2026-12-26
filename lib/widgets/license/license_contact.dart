import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/constants.dart';

class LicenseContact extends StatelessWidget {
  const LicenseContact({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isTranslated = l10n.localeName != L10n.fallbackLocale.languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.licenseContact, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),
        Text(
          AppConstants.contactEmail,
          style: TextStyle(color: theme.colorScheme.primary),
        ),
        if (isTranslated) ...[
          const SizedBox(height: 24),
          Text(
            l10n.licenseTranslationNote,
            key: const Key('license-translation-note'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );
  }
}
