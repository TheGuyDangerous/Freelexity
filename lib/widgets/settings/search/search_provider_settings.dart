import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../models/search_result.dart';
import '../common/muted_style.dart';
import '../common/settings_panel.dart';
import '../common/settings_panel_title.dart';
import 'google_slow_hint.dart';
import 'search_provider_picker.dart';

class SearchProviderSettings extends StatelessWidget {
  final SearchProviderType provider;
  final ValueChanged<SearchProviderType> onChanged;
  final bool hasBraveApiKey;

  const SearchProviderSettings({
    super.key,
    required this.provider,
    required this.onChanged,
    this.hasBraveApiKey = false,
  });

  static String descriptionFor(
    SearchProviderType provider,
    AppLocalizations l10n,
  ) => switch (provider) {
    SearchProviderType.brave => l10n.settingsBraveDescription,
    SearchProviderType.google => l10n.settingsGoogleDescription,
  };

  static String switchMessage(
    SearchProviderType provider,
    AppLocalizations l10n, {
    required bool hasBraveApiKey,
  }) {
    if (provider == SearchProviderType.google) {
      return l10n.settingsSwitchedToGoogle;
    }
    if (hasBraveApiKey) return l10n.settingsSwitchedToBrave;
    return l10n.settingsSwitchedToBraveNeedsKey;
  }

  void _selectProvider(BuildContext context, SearchProviderType selected) {
    if (selected == provider) return;
    onChanged(selected);
    final message = switchMessage(
      selected,
      context.l10n,
      hasBraveApiKey: hasBraveApiKey,
    );
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsPanel(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsPanelTitle(
              icon: Iconsax.search_status,
              title: l10n.settingsSearchProvider,
            ),
            const SizedBox(height: 16),
            SearchProviderPicker(
              selected: provider,
              onSelected: (selected) => _selectProvider(context, selected),
            ),
            const SizedBox(height: 12),
            Text(
              descriptionFor(provider, l10n),
              style: mutedStyle(theme, theme.textTheme.bodyMedium),
            ),
          ],
        ),
        if (provider == SearchProviderType.google) const GoogleSlowHint(),
      ],
    );
  }
}
