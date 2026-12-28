import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_menu_item.dart';
import '../../common/glass/glass_menu_row.dart';
import 'language_dialog.dart';

class LanguageMenu extends StatelessWidget {
  final String selected;
  final String current;
  final ValueChanged<String> onSelected;
  final Widget tile;

  const LanguageMenu({
    super.key,
    required this.selected,
    required this.current,
    required this.onSelected,
    required this.tile,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return GlassMenuRow<String>(
      label: l10n.settingsLanguageTitle,
      value: current,
      inset: 16,
      items: [
        GlassMenuItem(
          value: LanguageDialog.system,
          title: l10n.settingsLanguageSystem,
          isSelected: selected == LanguageDialog.system,
        ),
        for (final locale in L10n.supportedLocales)
          GlassMenuItem(
            value: locale.languageCode,
            title: lookupAppLocalizations(locale).languageName,
            isSelected: selected == locale.languageCode,
          ),
      ],
      onSelected: onSelected,
      fallback: tile,
      child: tile,
    );
  }
}
