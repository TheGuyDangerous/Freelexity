import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

class SettingsInfoDialog extends StatelessWidget {
  final String title;
  final String text;

  const SettingsInfoDialog({
    super.key,
    required this.title,
    required this.text,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String text,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => SettingsInfoDialog(title: title, text: text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.dialogClose),
        ),
      ],
    );
  }
}
