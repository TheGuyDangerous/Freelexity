import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../services/search/google/google_browser.dart';
import '../../../services/search/shared_search_state.dart';
import '../common/settings_link_tile.dart';

class ResetGoogleTile extends StatelessWidget {
  final GoogleBrowser? browser;

  const ResetGoogleTile({super.key, this.browser});

  Future<void> _reset(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    String message = l10n.settingsGoogleResetDone;
    try {
      await (browser ?? sharedGoogleSearch.browser).reset();
    } catch (_) {
      message = l10n.settingsGoogleResetFailed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsLinkTile(
      title: l10n.settingsGoogleReset,
      description: l10n.settingsGoogleResetDescription,
      icon: Iconsax.global_refresh,
      onTap: () => _reset(context),
    );
  }
}
