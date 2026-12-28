import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../utils/liquid_glass.dart';
import '../../widgets/license/license_body.dart';
import '../../widgets/settings/common/settings_page.dart';

class LicenseScreen extends StatelessWidget {
  const LicenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = context.l10n.licenseTitle;
    if (LiquidGlass.isAvailable) {
      return SettingsPage(title: title, body: const LicenseBody());
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        title: Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: const LicenseBody(),
    );
  }
}
