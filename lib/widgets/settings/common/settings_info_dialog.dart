import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_alert_action.dart';
import '../../common/glass/show_glass_alert.dart';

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
    return showGlassAlert<void>(
      context: context,
      title: title,
      text: text,
      actions: [GlassAlertAction(value: null, title: context.l10n.dialogClose)],
      fallback: (_) => SettingsInfoDialog(title: title, text: text),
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
