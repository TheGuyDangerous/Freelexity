import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class LanguageDialog extends StatelessWidget {
  static const String system = 'system';

  final String selected;

  const LanguageDialog({super.key, required this.selected});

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
              value: system,
              title: Text(l10n.settingsLanguageSystem),
            ),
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
