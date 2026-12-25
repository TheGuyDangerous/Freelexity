import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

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

  static const googleSlowHint =
      'Google results are read from Google\'s own pages, so searches take a '
      'few seconds longer than with Brave. Google sometimes answers with a '
      'CAPTCHA or cookie consent page, or only serves full browsers; you '
      'will see a message when that happens and can switch back to Brave.';

  /// The short explanation under the picker.
  static String descriptionFor(SearchProviderType provider) =>
      switch (provider) {
        SearchProviderType.brave =>
          'Fast results from the Brave Search API. Needs a Brave API key '
              '(API Keys section above).',
        SearchProviderType.google =>
          'Free, no API key needed. Results are scraped from Google Search.',
      };

  /// What the snackbar says after switching to [provider].
  static String switchMessage(
    SearchProviderType provider, {
    required bool hasBraveApiKey,
  }) =>
      switch (provider) {
        SearchProviderType.google =>
          'Switched to Google Search: no API key needed, but results load '
              'more slowly. Save to apply.',
        SearchProviderType.brave => hasBraveApiKey
            ? 'Switched to Brave Search. Save to apply.'
            : 'Switched to Brave Search. Add your Brave API key above, then '
                'save.',
      };

  void _select(BuildContext context, SearchProviderType selected) {
    if (selected == provider) return;
    onChanged(selected);
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(switchMessage(selected, hasBraveApiKey: hasBraveApiKey)),
        duration: const Duration(seconds: 4),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                  Text(
                    'Search provider',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<SearchProviderType>(
                key: const Key('searchProviderPicker'),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: SearchProviderType.brave,
                    icon: Icon(Iconsax.shield_search),
                    label: Text('Brave'),
                  ),
                  ButtonSegment(
                    value: SearchProviderType.google,
                    icon: Icon(Iconsax.global),
                    label: Text('Google'),
                  ),
                ],
                selected: {provider},
                onSelectionChanged: (selection) =>
                    _select(context, selection.first),
              ),
              const SizedBox(height: 12),
              Text(descriptionFor(provider), style: mutedText),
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
                Icon(Iconsax.timer_1,
                    size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(googleSlowHint, style: mutedText)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
