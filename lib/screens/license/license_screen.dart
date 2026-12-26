import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';
import '../../l10n/l10n.dart';
import '../../utils/constants.dart';

class LicenseScreen extends StatelessWidget {
  const LicenseScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        title: Text(
          l10n.licenseTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16) +
            MediaQuery.paddingOf(context).copyWith(top: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Iconsax.document,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.licenseHeading(AppConstants.appName),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.licenseCopyright(
                  '${DateTime.now().year}', 'Sannidhya Dubey'),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.licenseGrant,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            _buildLicensePoint(context, l10n.licenseCondition1),
            _buildLicensePoint(context, l10n.licenseCondition2),
            _buildLicensePoint(context, l10n.licenseCondition3),
            const SizedBox(height: 24),
            Text(
              l10n.licenseDisclaimer,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.licenseContact,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(
              AppConstants.contactEmail,
              style: TextStyle(color: theme.colorScheme.primary),
            ),
            // A translation of a license is a courtesy; the original counts.
            if (l10n.localeName != L10n.fallbackLocale.languageCode) ...[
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
        ),
      ),
    );
  }

  Widget _buildLicensePoint(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Iconsax.tick_square,
            size: 16,
            color: theme.colorScheme.primary.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
