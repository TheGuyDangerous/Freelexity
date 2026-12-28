import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../common/glass/glass_alert_action.dart';
import '../../common/glass/show_glass_alert.dart';

Future<bool> confirmRemoval(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
}) async {
  final isConfirmed = await showGlassAlert<bool>(
    context: context,
    title: title,
    text: text,
    actions: [
      GlassAlertAction(
        value: false,
        title: context.l10n.dialogCancel,
        isCancel: true,
      ),
      GlassAlertAction(value: true, title: action, isDestructive: true),
    ],
    fallback: (_) => const SizedBox.shrink(),
  );
  return isConfirmed ?? false;
}
