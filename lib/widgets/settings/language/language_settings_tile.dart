import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/locale_provider.dart';
import 'language_dialog.dart';
import '../common/settings_link_tile.dart';

class LanguageSettingsTile extends StatelessWidget {
  const LanguageSettingsTile({super.key});

  Future<void> _pickLanguage(
    BuildContext context,
    LocaleProvider provider,
  ) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => LanguageDialog(
        selected: provider.locale?.languageCode ?? LanguageDialog.system,
      ),
    );
    if (picked == null) return;
    await provider.setLocale(
      picked == LanguageDialog.system ? null : Locale(picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = Provider.of<LocaleProvider>(context);
    final chosen = provider.locale;

    return SettingsLinkTile(
      key: const Key('language-setting'),
      title: l10n.settingsLanguageTitle,
      description: chosen == null
          ? l10n.settingsLanguageSystemCurrent(l10n.languageName)
          : lookupAppLocalizations(chosen).languageName,
      icon: Iconsax.language_square,
      onTap: () => _pickLanguage(context, provider),
    );
  }
}
