import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/locale_provider.dart';
import '../../../utils/liquid_glass.dart';
import '../common/settings_link_tile.dart';
import 'language_dialog.dart';
import 'language_menu.dart';

class LanguageSettingsTile extends StatelessWidget {
  const LanguageSettingsTile({super.key});

  Future<void> _askForLanguage(BuildContext context, String selected) async {
    final provider = Provider.of<LocaleProvider>(context, listen: false);
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => LanguageDialog(selected: selected),
    );
    if (picked != null) await _save(provider, picked);
  }

  Future<void> _save(LocaleProvider provider, String picked) => provider
      .setLocale(picked == LanguageDialog.system ? null : Locale(picked));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = Provider.of<LocaleProvider>(context);
    final chosen = provider.locale;
    final selected = chosen?.languageCode ?? LanguageDialog.system;
    final current = chosen == null
        ? l10n.settingsLanguageSystemCurrent(l10n.languageName)
        : lookupAppLocalizations(chosen).languageName;

    return LanguageMenu(
      selected: selected,
      current: current,
      onSelected: (picked) => _save(provider, picked),
      tile: SettingsLinkTile(
        key: const Key('language-setting'),
        title: l10n.settingsLanguageTitle,
        description: current,
        icon: Iconsax.language_square,
        trailing: LiquidGlass.isAvailable ? const SizedBox(width: 16) : null,
        onTap: () => _askForLanguage(context, selected),
      ),
    );
  }
}
