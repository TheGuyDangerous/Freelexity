import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../widgets/common/glass/glass_back_button.dart';
import '../../widgets/common/glass/glass_icon_button.dart';
import '../../widgets/license/license_contact.dart';
import '../../widgets/license/license_header.dart';
import '../../widgets/license/license_text.dart';

class LicenseScreen extends StatelessWidget {
  const LicenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        leadingWidth: GlassIconButton.barWidth,
        leading: GlassBackButton.inBar,
        title: Text(
          context.l10n.licenseTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(16) +
            MediaQuery.paddingOf(context).copyWith(top: 0),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LicenseHeader(),
            SizedBox(height: 24),
            LicenseText(),
            SizedBox(height: 24),
            LicenseContact(),
          ],
        ),
      ),
    );
  }
}
