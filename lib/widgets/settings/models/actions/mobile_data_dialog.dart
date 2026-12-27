import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../services/llm/on_device/catalog/curated_model.dart';
import '../../../../utils/format/byte_format.dart';

class MobileDataDialog extends StatelessWidget {
  final CuratedModel model;

  const MobileDataDialog({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = formatBytes(model.sizeBytes, l10n);

    return AlertDialog(
      title: Text(l10n.modelsMobileTitle),
      content: Text(l10n.modelsMobileBody(model.name, size)),
      actions: [
        TextButton(
          key: const Key('wait-for-wifi'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.modelsMobileWait),
        ),
        TextButton(
          key: const Key('use-mobile-data'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.modelsMobileUse),
        ),
      ],
    );
  }
}
