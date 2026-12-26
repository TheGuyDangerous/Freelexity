import 'package:material_ui/material_ui.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../l10n/locale_provider.dart';

/// The settings entry for the app language: shows the language in use and
/// opens a picker with the phone's language and every language the app has.
///
/// The choice applies at once, like the theme, and needs no saving.
class LanguageSettingsTile extends StatelessWidget {
  const LanguageSettingsTile({super.key});

  /// What the picker returns for "System default".
  static const String _system = 'system';

  Future<void> _pick(BuildContext context, LocaleProvider provider) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (context) =>
          _LanguageDialog(selected: provider.locale?.languageCode ?? _system),
    );
    if (picked == null) return;
    await provider.setLocale(picked == _system ? null : Locale(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<LocaleProvider>();
    final chosen = provider.locale;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // A Material, not a decorated Container, so the ListTile's ink shows.
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const Key('language-setting'),
        title: Text(
          l10n.settingsLanguageTitle,
          style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        subtitle: Text(
          chosen == null
              ? l10n.settingsLanguageSystemCurrent(l10n.languageName)
              : lookupAppLocalizations(chosen).languageName,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Iconsax.language_square, color: scheme.primary, size: 20),
        ),
        trailing: Icon(
          Iconsax.arrow_right_3,
          color: scheme.onSurface.withValues(alpha: 0.5),
        ),
        onTap: () => _pick(context, provider),
      ),
    );
  }
}

class _LanguageDialog extends StatelessWidget {
  const _LanguageDialog({required this.selected});

  /// A language code, or [LanguageSettingsTile._system].
  final String selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.settingsLanguageDialogTitle),
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      content: RadioGroup<String>(
        groupValue: selected,
        onChanged: (value) => Navigator.of(context).pop(value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              key: const Key('language-system'),
              value: LanguageSettingsTile._system,
              title: Text(l10n.settingsLanguageSystem),
            ),
            // Each language under its own name, so it can be found from
            // any other language.
            for (final locale in L10n.supportedLocales)
              RadioListTile<String>(
                key: Key('language-${locale.languageCode}'),
                value: locale.languageCode,
                title: Text(lookupAppLocalizations(locale).languageName),
              ),
          ],
        ),
      ),
    );
  }
}
