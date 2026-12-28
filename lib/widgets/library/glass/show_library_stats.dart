import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../screens/library/library_controller.dart';
import '../../../utils/format/number_formatter.dart';
import '../../settings/common/settings_info_dialog.dart';

Future<void> showLibraryStats(
  BuildContext context,
  LibraryController controller,
) {
  final l10n = context.l10n;
  final total = controller.itemCount;
  final saved = controller.savedCount;

  return SettingsInfoDialog.show(
    context,
    title: l10n.libraryStatsTitle,
    text: [
      '${l10n.libraryStatsTotal}: ${formatNumber(total, l10n)}',
      '${l10n.libraryStatsSaved}: ${formatNumber(saved, l10n)}',
      '${l10n.libraryStatsHistory}: ${formatNumber(total - saved, l10n)}',
    ].join('\n'),
  );
}
