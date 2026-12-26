import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';

import '../../l10n/l10n.dart';
import '../../models/search_result.dart';

/// Lets the user pick the web search provider, explains what each one
/// needs, and confirms a switch with a snackbar.
class SearchProviderSettings extends StatelessWidget {
  const SearchProviderSettings({
    super.key,
    required this.provider,
    required this.onChanged,
    this.hasBraveApiKey = false,
  });

  final SearchProviderType provider;
  final ValueChanged<SearchProviderType> onChanged;

  /// Whether a Brave API key has been entered, to tailor the hints.
  final bool hasBraveApiKey;

  /// The short explanation under the picker.
  static String descriptionFor(
    SearchProviderType provider,
    AppLocalizations l10n,
  ) => switch (provider) {
    SearchProviderType.brave => l10n.settingsBraveDescription,
    SearchProviderType.google => l10n.settingsGoogleDescription,
  };

  /// What the snackbar says after switching to [provider].
  static String switchMessage(
    SearchProviderType provider,
    AppLocalizations l10n, {
    required bool hasBraveApiKey,
  }) => switch (provider) {
    SearchProviderType.google => l10n.settingsSwitchedToGoogle,
    SearchProviderType.brave =>
      hasBraveApiKey
          ? l10n.settingsSwitchedToBrave
          : l10n.settingsSwitchedToBraveNeedsKey,
  };

  void _select(BuildContext context, SearchProviderType selected) {
    if (selected == provider) return;
    onChanged(selected);
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            switchMessage(
              selected,
              context.l10n,
              hasBraveApiKey: hasBraveApiKey,
            ),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final mutedText = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Iconsax.search_status,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.settingsSearchProvider,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<SearchProviderType>(
                key: const Key('searchProviderPicker'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: SearchProviderType.brave,
                    icon: const Icon(Iconsax.shield_search),
                    label: Text(SearchProviderType.brave.shortLabel),
                  ),
                  ButtonSegment(
                    value: SearchProviderType.google,
                    icon: const Icon(Iconsax.global),
                    label: Text(SearchProviderType.google.shortLabel),
                  ),
                ],
                selected: {provider},
                onSelectionChanged: (selection) =>
                    _select(context, selection.first),
              ),
              const SizedBox(height: 12),
              Text(descriptionFor(provider, l10n), style: mutedText),
            ],
          ),
        ),
        if (provider == SearchProviderType.google) ...[
          const SizedBox(height: 12),
          Container(
            key: const Key('googleSlowHint'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Iconsax.timer_1,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.settingsGoogleSlowHint, style: mutedText),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
