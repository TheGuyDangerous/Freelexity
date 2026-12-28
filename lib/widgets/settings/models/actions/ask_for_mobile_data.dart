import 'package:flutter/widgets.dart';

import '../../../../l10n/l10n.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../../utils/format/byte_format.dart';
import '../../../common/glass/glass_alert_action.dart';
import '../../../common/glass/show_glass_alert.dart';
import 'mobile_data_dialog.dart';

Future<bool?> askForMobileData(BuildContext context, CuratedModel model) {
  final l10n = context.l10n;

  return showGlassAlert<bool?>(
    context: context,
    title: l10n.modelsMobileTitle,
    text: l10n.modelsMobileBody(model.name, formatBytes(model.sizeBytes, l10n)),
    actions: [
      GlassAlertAction(value: false, title: l10n.modelsMobileWait),
      GlassAlertAction(value: true, title: l10n.modelsMobileUse),
      GlassAlertAction(value: null, title: l10n.dialogCancel, isCancel: true),
    ],
    fallback: (_) => MobileDataDialog(model: model),
  );
}
